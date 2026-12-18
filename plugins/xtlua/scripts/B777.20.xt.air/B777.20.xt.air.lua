--[[
*****************************************************************************************
* Script Name: Air
* Author Name: remenkemi 
* Script Description: Pneumatic and pressurization-related systems
*****************************************************************************************
--]]

dofile("../../../libs/utils.lua")

--*************************************************************************************--
--**                             XTLUA GLOBAL VARIABLES                              **--
--*************************************************************************************--

--[[
SIM_PERIOD - this contains the duration of the current frame in seconds (so it is alway a
fraction).  Use this to normalize rates,  e.g. to add 3 units of fuel per second in a
per-frame callback you’d do fuel = fuel + 3 * SIM_PERIOD.

IN_REPLAY - evaluates to 0 if replay is off, 1 if replay mode is on
--]]

--*************************************************************************************--
--**                                CREATE VARIABLES                                 **--
--*************************************************************************************--



--*************************************************************************************--
--**                             FIND X-PLANE DATAREFS                               **--
--*************************************************************************************--



--*************************************************************************************--
--**                              FIND CUSTOM DATAREFS                               **--
--*************************************************************************************--



--*************************************************************************************--
--**                             CUSTOM DATAREF HANDLERS                             **--
--*************************************************************************************--



--*************************************************************************************--
--**                              CREATE CUSTOM DATAREFS                             **--
--*************************************************************************************--



--*************************************************************************************--
--**                             X-PLANE COMMAND HANDLERS                            **--
--*************************************************************************************--



--*************************************************************************************--
--**                             REPLACE X-PLANE COMMANDS                            **--
--*************************************************************************************--



--*************************************************************************************--
--**                             CUSTOM COMMAND HANDLERS                             **--
--*************************************************************************************--



--*************************************************************************************--
--**                             CREATE CUSTOM COMMANDS                               **--
--*************************************************************************************--



--*************************************************************************************--
--**                                      CODE                                       **--
--*************************************************************************************--

--Bleed Air (General)
B777DR_bleed_valves_status = deferred_dataref("Strato/777/air/bleed_valves_status", "array[3]") -- eng 1, 2, apu
-- ^ these are for the synopticm 1 for open and 2 for flow. off vs auto will just be vars (switch pos animated off of)

--hyd

--B777DR_synoptic_flow = deferred_dataref("Strato/777/air/synoptic_flow", "number[21]")
--B777DR_synoptic_open = deferred_dataref("Strato/777/air/synoptic_open", "number[12]")


-- Anti Ice
B777DR_engine_anti_ice_valves_status = deferred_dataref("Strato/777/air/engine_anti_ice_valves_status", "array[2]") -- L, R
B777DR_wing_anti_ice_valves_status = deferred_dataref("Strato/777/air/wing_anti_ice_valves_status", "array[2]") -- L, R

-- Hydraulic Pumps
B777DR_duct_press = deferred_dataref("Strato/777/air/duct_press", "array[2]") -- L, R

-- Starters
B777DR_starter_valve_status = deferred_dataref("Strato/777/air/starter_valve_status", "array[3]") -- L, R, APU

-- Air Conditioning
B777DR_zone_temps_status = deferred_dataref("Strato/777/air/zone_temps_status", "array[9]")  -- cockpit, 6 zones, aft, bulkhead, fwd
B777DR_trim_air_valves_status = deferred_dataref("Strato/777/air/trim_air_valves_status", "array[3]") -- L, R, cockpit?
B777DR_pack_valves_status = deferred_dataref("Strato/777/air/pack_valves_status", "array[2]") -- L, R
B777DR_equip_cooling_status = deferred_dataref("Strato/777/air/equip_cooling_status", "number") -- not sure if necessary, maybe just switch needed
B777DR_recirc_fan_status = deferred_dataref("Strato/777/air/recirc_fan_status", "number") -- not sure if necessary, maybe just switch needed

B777DR_zone_temps_target = deferred_dataref("Strato/777/air/zone_temps_target", "array[10]") -- cockpit, 6 zones, aft, bulkhead, fwd, master

-- Pressurization
B777DR_outflow_valve_pos_status = deferred_dataref("Strato/777/air/outflow_valve_pos_status", "array[2]") -- foreward, aft
B777DR_landing_alt_val = deferred_dataref("Strato/777/air/landing_alt_val", "number")

B777DR_pack_trim_sw_pos = deferred_dataref("Strato/777/air/pack_trim_sw_pos", "array[4]")
-- FCOM 2.40. Use real bleed valves and packs. Duct display pressure and
-- time constants are approximations. X-Plane supplies actual bleed availability.
airGround=find_dataref("sim/flightmodel/failures/onground_any")
airAlt=find_dataref("sim/flightmodel2/position/pressure_altitude")
airN2=find_dataref("sim/cockpit2/engine/indicators/N2_percent")
airRunning=find_dataref("sim/flightmodel2/engines/engine_is_burning_fuel")
airAPU=find_dataref("sim/cockpit2/electrical/APU_N1_percent")
airEngineValve=find_dataref("sim/cockpit2/bleedair/actuators/engine_bleed_sov")
airApuValve=find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
airCart=find_dataref("sim/cockpit2/bleedair/actuators/gpu_bleed")
airLeft=find_dataref("sim/cockpit2/bleedair/actuators/isol_valve_left")
airRight=find_dataref("sim/cockpit2/bleedair/actuators/isol_valve_right")
airPackL=find_dataref("sim/cockpit2/bleedair/actuators/pack_left")
airPackR=find_dataref("sim/cockpit2/bleedair/actuators/pack_right")
airSupplyL=find_dataref("sim/cockpit2/bleedair/indicators/bleed_available_left")
airSupplyR=find_dataref("sim/cockpit2/bleedair/indicators/bleed_available_right")
airWing=find_dataref("sim/cockpit2/ice/ice_surfce_heat_on")
airIce=find_dataref("sim/cockpit2/ice/ice_inlet_heat_on_per_engine")
airDemand=find_dataref("Strato/777/air/duct_demand")
airIso=find_dataref("Strato/777/air/isolation_valves_status")
airIsoSwitch=find_dataref("Strato/777/air/isolation_valves_sw_pos")
airBleedSwitch=find_dataref("Strato/777/air/bleed_valves_sw_pos")
airADP=find_dataref("Strato/777/hydraulics/pump/demand/actual")
airCabin=find_dataref("sim/cockpit2/pressurization/indicators/cabin_altitude_ft")
airVvi=find_dataref("sim/flightmodel/position/vh_ind_fpm")
airBaro=find_dataref("sim/cockpit2/gauges/actuators/barometer_setting_in_hg_pilot")
airCabinTarget=find_dataref("sim/cockpit2/pressurization/actuators/cabin_altitude_ft")
airCabinRate=find_dataref("sim/cockpit2/pressurization/actuators/cabin_vvi_fpm")
airThrottle=find_dataref("sim/cockpit2/engine/actuators/throttle_ratio_all")
airCruise=find_dataref("Strato/777/air/cruise_ft")
airDest=find_dataref("Strato/777/air/destination_ft")
airDestValid=find_dataref("Strato/777/air/destination_valid")
airLandingManual=find_dataref("Strato/777/air/landing_alt_man")
airMissing=find_dataref("Strato/777/air/landing_alt_missing")
airValves=find_dataref("Strato/777/air/outflow_valve_auto")
airMode=find_dataref("Strato/777/air/cabin_mode")
local iso,bleed,pack,trim,manual={},{},{},{},{}
local high,field,descent,land,low
local function bit(v) return v and 1 or 0 end
local function clamp(v,l,h)return math.max(l,math.min(h,v)) end
local function toggle(key,list,i)
    deferred_command("Strato/777/air/"..key,key,function(p)
        if p==0 then list[i]=not list[i] end
    end)
end
for i,key in ipairs({"L","C","R"}) do toggle("isln_"..key.."_sw",iso,i) end
for i,key in ipairs({"eng_L_sw","eng_R_sw","apu_sw"}) do toggle(key,bleed,i) end
for i,key in ipairs({"L","R"}) do
    toggle("pack_"..key.."_sw",pack,i)
    toggle("trim_"..key.."_sw",trim,i)
end
P_min_rate=find_dataref("Strato/777/air/press/min_rate")
P_external=find_dataref("Strato/777/air/press/external")
P_leak=find_dataref("Strato/777/air/press/leak")
P_port_fault=find_dataref("Strato/777/air/press/port_fault")
P_climb_sec=find_dataref("Strato/777/air/press/climb_sec")
P_descent_sec=find_dataref("Strato/777/air/press/descent_sec")
P_tod=find_dataref("Strato/777/air/press/tod")
P_ldg_turn=find_dataref("Strato/777/air/press/ldg_turn")
P_phase=find_dataref("Strato/777/air/press/phase")
P_schedule=find_dataref("Strato/777/air/press/schedule")
P_rate_limit=find_dataref("Strato/777/air/press/rate_limit")
P_control=find_dataref("Strato/777/air/press/control")
P_auto_fail=find_dataref("Strato/777/air/press/auto_fail")
P_positive=find_dataref("Strato/777/air/press/positive")
P_negative=find_dataref("Strato/777/air/press/negative")
P_limiter=find_dataref("Strato/777/air/press/limiter")
P_cabin_ft=find_dataref("Strato/777/air/press/cabin_ft")
P_cabin_fpm=find_dataref("Strato/777/air/press/cabin_fpm")
P_delta=find_dataref("Strato/777/air/press/delta")
P_cab_color=find_dataref("Strato/777/air/press/cab_color")
P_dp_color=find_dataref("Strato/777/air/press/dp_color")
P_visible=find_dataref("Strato/777/air/press/visible")
P_landing_valid=find_dataref("Strato/777/air/press/landing_valid")
P_warning=find_dataref("Strato/777/air/press/warning")
P_preflight=find_dataref("Strato/777/air/press/preflight")
P_channel_fail=find_dataref("Strato/777/air/press/channel_fail")
P_motor_fail=find_dataref("Strato/777/air/press/motor_fail")
P_jam=find_dataref("Strato/777/air/press/jam")
P_legacy_motor=find_dataref("Strato/777/air/press/legacy_motor")
P_drive=find_dataref("Strato/777/air/press/drive")
P_man_light=find_dataref("Strato/777/air/press/man_light")
P_command=find_dataref("Strato/777/air/press/command")
P_authority=find_dataref("Strato/777/air/press/authority")
P_advisory=find_dataref("Strato/777/air/press/advisory")
P_outflow=find_dataref("Strato/777/air/press/outflow")
P_page=find_dataref("Strato/777/displays/eicas_mode")
P_speed=find_dataref("sim/flightmodel/position/groundspeed")
P_n1=find_dataref("sim/cockpit2/engine/indicators/N1_percent")
P_measured_vvi=find_dataref("sim/cockpit2/pressurization/indicators/cabin_vvi_fpm")
P_input=find_dataref("Strato/777/native/v1/press_in")
P_output=find_dataref("Strato/777/native/v1/press_out")
-- FCOM 2.10, 2.30. Independent momentary manual drives. Ignore a
-- held command that was started while the switch was in AUTO.
local function outflow(name,i)
    deferred_command("Strato/777/air/outflow_"..name.."_auto",name,function(p)
        if p==0 then airValves[i]=1-airValves[i] manual[i]=0 P_drive[i]=0 end
    end)
    for _,suffix in ipairs({"open","close"}) do
        local direction=suffix=="open" and 1 or -1
        deferred_command("Strato/777/air/outflow_"..name.."_"..suffix,suffix,function(p)
            if p==0 and airValves[i]==0 then manual[i]=direction
            elseif p==2 and manual[i]==direction then manual[i]=0 end
            P_drive[i]=manual[i]
        end)
    end
end
outflow("fwd",0)
outflow("aft",1)
local repeatTime=0
deferred_command("Strato/777/air/landing_alt_man","Landing altitude mode",function(p)
    if p~=0 then return end
    land=clamp(B777DR_landing_alt_val,-1000,14000)
    airLandingManual=1-airLandingManual
    P_ldg_turn,repeatTime=0,0
end)
local function detent(name,dir)
    deferred_command("Strato/777/air/landing_alt_"..name,name,function(p)
        if p==2 then
            if P_ldg_turn==dir then P_ldg_turn,repeatTime=0,0 end
        elseif p==0 and airLandingManual==1 then
            P_ldg_turn,repeatTime=dir,0
            land=clamp(land+(math.abs(dir)==1 and 100*dir or 250*dir),-1000,14000)
        end
    end)
end
detent("up",1) detent("dn",-1) detent("up_fast",2) detent("dn_fast",-2)

-- Same exact-key protocol as AIR. Separate arrays keep the v2 AIR ABI
-- available to existing consumers, even during a partial initialization.
function pressResult(i,k)
    local request=k+1
    if P_input[i]~=request then P_input[i]=request end
    local value=P_output[i]-request*4096-1
    if value>=0 and value<4095 and value%1==0 then return value end
end
local function bits(...)
    local k=0
    for j=1,select("#",...) do if select(j,...) then k=k+2^(j-1) end end
    return k
end
local function channels()
    local l,r,mask=0,0,0
    for i=0,1 do
        local ok=P_jam[i]~=1
        if ok and P_channel_fail[i]==0 then l=l+2^i end
        if ok and P_channel_fail[i+2]==0 then r=r+2^i end
        if airValves[i]==1 then mask=mask+2^i end
    end
    local cargo=A_cargo_fire[0]==1 or A_cargo_fire[1]==1 or A_switchStatus[2]==1
    local res=pressResult(0,l+r*4+mask*16+bit(cargo)*64)
    if not res then
        local function available(m)
            return (mask%2)*(m%2)+2*math.floor(mask/2)*math.floor(m/2)
        end
        local a,b=available(l),available(r)
        res=math.max(a,b)+bit(b>a)*4+bit(cargo or l~=3 or r~=3)*8+bit(a+b==0)*16
    end
    P_control=res%4==0 and 0 or (NG_flag(res,4) and 2 or 1)
    P_auto_fail=bit(NG_flag(res,16))
    for j=0,1 do
        P_authority[j]=bit(NG_flag(res,2^j))
        P_advisory[j]=1-P_authority[j]
        P_man_light[j]=bit((airPowerReady~=1 or airBattery>18) and (airValves[j]==0 or airTest==1))
    end
    return NG_flag(res,8)
end
local function action(j,limit,vent)
    local jam,man,can=P_jam[j]==1,airValves[j]==0,P_motor_fail[j]~=1
    local up,down,auto=manual[j]>0,manual[j]<0,P_authority[j]==1
    local result=pressResult(j+2,bits(jam,man,can,up,down,auto,limit,vent))
    if result then return result end
    if jam then return 0 end
    if man then return can and (up and 1 or down and 2 or 0) or 0 end
    return auto and (vent and 5 or limit and 4 or 3) or 0
end
local function indications(h,dp,valid,phase)
    local highLand=B777DR_landing_alt_val>9650
    local inhibit=phase==1
    local res=pressResult(4,bits(valid,highLand,h>=10000,h>=14200,h>=15000,inhibit,h>8500,dp>=8.8,dp>=9.1))
    if not res then
        local warn=not inhibit and h>=(not valid and 15000 or highLand and 14200 or 10000)
        res=(warn and 18 or h>8500 and 1 or 0)+(dp>=9.1 and 8 or dp>=8.8 and 4 or 0)
    end
    P_cab_color,P_dp_color,P_warning=res%4,math.floor(res/4)%4,bit(res>=16)
    local lowL=B777DR_duct_press[0]<11 and A_duct_invalid[0]==0
    local lowR=B777DR_duct_press[1]<11 and A_duct_invalid[1]==0
    local show=pressResult(5,bits(P_page==1,airLandingManual==1,P_advisory[0]==1,P_advisory[1]==1,
        airMissing==1,P_cab_color~=0,P_dp_color~=0,lowL,airRunning[0]==1,lowR,airRunning[1]==1))
    P_visible=show or bit(P_page==1 or airLandingManual==1 or P_advisory[0]+P_advisory[1]>0 or airMissing==1
        or P_cab_color+P_dp_color>0 or (lowL and airRunning[0]==1) or (lowR and airRunning[1]==1))
end

-- Passenger 300ER air supply, pack protection and AIR display.
dofile("../../../libs/nextgen.lua")
NG_bind("air","v2")
A_isln_jam=find_dataref("Strato/777/air/isln_jam")
A_isln_failed=find_dataref("Strato/777/air/isln_failed")
A_isln_closed_light=find_dataref("Strato/777/air/isln_closed_light")
A_bleed_failed=find_dataref("Strato/777/air/bleed_failed")
A_bleed_off_light=find_dataref("Strato/777/air/bleed_off_light")
A_bleed_alert=find_dataref("Strato/777/air/bleed_alert")
A_leak=find_dataref("Strato/777/air/leak")
A_loss=find_dataref("Strato/777/air/loss")
A_pack_trip=find_dataref("Strato/777/air/pack_trip")
A_pack_fault=find_dataref("Strato/777/air/pack_fault")
A_pack_acm_failed=find_dataref("Strato/777/air/pack_acm_failed")
A_pack_standby=find_dataref("Strato/777/air/pack_standby")
A_pack_off_light=find_dataref("Strato/777/air/pack_off_light")
A_trim_trip=find_dataref("Strato/777/air/trim_trip")
A_trim_fault=find_dataref("Strato/777/air/trim_fault")
A_trim_fault_light=find_dataref("Strato/777/air/trim_fault_light")
A_duct_invalid=find_dataref("Strato/777/air/duct_invalid")
A_hyd_duct_press=find_dataref("Strato/777/air/hyd_duct_press")
A_temp_selector=find_dataref("Strato/777/air/temp_selector")
A_zone_offset=find_dataref("Strato/777/air/zone_offset")
A_cargo_high=find_dataref("Strato/777/air/cargo_high")
A_zone_invalid=find_dataref("Strato/777/air/zone_invalid")
A_segment=find_dataref("Strato/777/air/segment")
A_isln_flow=find_dataref("Strato/777/air/isln_flow")
A_pack_invalid=find_dataref("Strato/777/air/pack_invalid")
A_ready=find_dataref("Strato/777/air/ready")
A_apu_running=find_dataref("Strato/777/air/apu_running")
A_ground_air=find_dataref("Strato/777/air/ground_air")
A_start_hold=find_dataref("Strato/777/air/start_hold")
A_apu_fire=find_dataref("Strato/777/air/apu_fire")
A_fd_trim=find_dataref("Strato/777/air/fd_trim")
A_airflow_inhibit=find_dataref("Strato/777/air/airflow_inhibit")
airOAT=find_dataref("sim/cockpit2/temperature/outside_air_temp_degc")
airStall=find_dataref("sim/cockpit2/annunciators/stall_warning")
airFire=find_dataref("Strato/777/fuel/fire_handle")
airTest=find_dataref("Strato/777/cockpit/annunciator/test_mode")
airPowerReady=find_dataref("Strato/777/electrical/ready")
airBattery=find_dataref("Strato/777/electrical/battery_bus")

A_upper_failed=find_dataref("Strato/777/air/upper_failed")
A_lower_failed=find_dataref("Strato/777/air/lower_failed")
A_ctc_backup=find_dataref("Strato/777/air/ctc_backup")
A_switchStatus=find_dataref("Strato/777/controls/panel_status")
A_cargo_fire=find_dataref("Strato/777/air/cargo_fire")
A_flow_lbm=find_dataref("Strato/777/air/flow_lbm")
A_flow_target=find_dataref("Strato/777/air/flow_target")
A_upper_flow=find_dataref("Strato/777/air/upper_flow")
A_lower_flow=find_dataref("Strato/777/air/lower_flow")
A_schedule=find_dataref("Strato/777/air/schedule")
A_apu_demand=find_dataref("Strato/777/air/apu_demand")
A_recirc_select=find_dataref("Strato/777/air/recirc_select")
A_fan_failed=find_dataref("Strato/777/air/fan_failed")
A_fan_trip=find_dataref("Strato/777/air/fan_trip")
A_outlet_c=find_dataref("Strato/777/air/outlet_c")
A_compressor_c=find_dataref("Strato/777/air/compressor_c")
A_temp_invalid=find_dataref("Strato/777/air/temp_invalid")
A_overheat_latch=find_dataref("Strato/777/air/overheat_latch")
A_backup_full_open=find_dataref("Strato/777/air/backup_full_open")
A_apu_entry=find_dataref("Strato/777/air/apu_entry")
A_apu_state=find_dataref("Strato/777/air/apu_state")
A_apu_wait=find_dataref("Strato/777/air/apu_wait")
A_takeoff_elapsed=find_dataref("Strato/777/air/takeoff_elapsed")
A_preflight_test=find_dataref("Strato/777/air/preflight_test")
A_reset_pressed=find_dataref("Strato/777/air/reset_pressed")

local hold,previousStart,cruiseGain
local function airCommand(name,fn)
    deferred_command("Strato/777/air/"..name,name,function(p) if p==0 then fn() end end)
end
deferred_command("Strato/777/air/cond_reset","Air conditioning reset",function(p)
    A_reset_pressed=bit(p~=2)
    if p~=0 then return end
    for i=0,3 do if A_fan_trip[i]==0 then A_fan_failed[i]=0 end end
    for j=0,1 do
        if A_pack_trip[j]==0 and A_overheat_latch[j]==0 and (A_upper_failed[j]==0 or A_lower_failed[j]==0) then A_pack_fault[j]=0 end
        if A_trim_trip[j]==0 then A_trim_fault[j]=0 end
    end
end)
-- Ground maintenance input for the offline leak injections. AIR COND
-- RESET must never release the bleed system's protective isolation.
airCommand("maintenance_reset",function()
    if airGround==1 then
        for i=0,4 do if A_leak[i]==0 then A_loss[i]=0 end end
    end
end)
local function selectors(j,zone,cargo)
    local function adjust(d) A_temp_selector[j]=clamp(A_temp_selector[j]+d,18,29) end
    airCommand(zone.."_cool",function() adjust(-1) end)
    airCommand(zone.."_warm",function() adjust(1) end)
    airCommand(cargo.."_high",function() A_cargo_high[j]=1-A_cargo_high[j] end)
end
selectors(0,"deck","aft")
selectors(1,"cabin","bulk")

airCommand("recirc_upper",function() A_recirc_select[0]=1-A_recirc_select[0] end)
airCommand("recirc_lower",function() A_recirc_select[1]=1-A_recirc_select[1] end)

-- FCOM 2.40 and 11.40. The FMC is the sole writer of apu_entry.
-- A new positive edge requests APU and a negative one deletes it.
airRating=find_dataref("Strato/777/engines/rating_mode")
local lastEntry,dualSeconds,rollSeconds,flightSeconds,wasGround,bitSeconds
local packMotion={}
local function initializePacks()
    lastEntry=A_apu_entry
    dualSeconds,rollSeconds,flightSeconds,bitSeconds=0,nil,0,0
    wasGround=airGround==1
    A_apu_state,A_apu_wait,A_takeoff_elapsed=0,0,0
    for j=0,1 do
        packMotion[j]={flow=0,phase="closed",seconds=0,high=airAlt>=26000}
        A_outlet_c[j],A_compressor_c[j]=18,0
        A_overheat_latch[j],A_backup_full_open[j]=0,0
    end
end

-- AMM 21-51-00-011. Simulated sensor inputs in degrees C. The pack
-- and compressor temperature validity bits are independent.
local function protectPack(j,dt)
    local m=packMotion[j]
    local validOutlet=A_temp_invalid[j]%2==0
    local validCompressor=A_temp_invalid[j]<2
    local hotOutlet=validOutlet and A_ctc_backup[j]==1 and A_outlet_c[j]>99
    local hotCompressor=validCompressor and A_compressor_c[j]>254
    m.hotOutlet=hotOutlet and (m.hotOutlet or 0)+dt or 0
    m.hotCompressor=hotCompressor and (m.hotCompressor or 0)+dt or 0
    if m.hotOutlet>10.000001 or m.hotCompressor>5.000001 then
        A_overheat_latch[j]=1
    elseif not pack[j+1] and not hotOutlet and not hotCompressor and validOutlet and validCompressor then
        A_overheat_latch[j]=0
    end
    if A_overheat_latch[j]==1 then A_pack_fault[j]=1
    elseif m.heatTrip and A_pack_trip[j]==0 and (A_upper_failed[j]==0 or A_lower_failed[j]==0) then
        A_pack_fault[j]=0
    end
    m.heatTrip=A_overheat_latch[j]==1
end

local function backupStep(j,sch,dt)
    local m=packMotion[j]
    local invalid=A_temp_invalid[j]~=0
    local regulating=A_ctc_backup[j]==1 and sch>0 and sch~=4 and not invalid and pack[j+1] and A_pack_fault[j]==0
    local direction=0
    if regulating then
        if A_outlet_c[j]<4 then direction=1 elseif A_outlet_c[j]>43 then direction=-1 end
    end
    if direction==0 then
        m.step,m.delay=0,0
    else
        if m.direction~=direction then
            m.step=clamp((m.step or 0)+direction,0,2)
            m.delay=0
        end
        m.delay=m.delay+dt
        if m.delay>=30-1e-6 then
            m.step=clamp(m.step+direction,0,2)
            m.delay=m.delay-30
        end
    end
    m.direction=direction
    return invalid and 3 or m.step
end

local function manageTakeoff(dt,ground,starting,cart)
    local both=airRunning[0]==1 and airRunning[1]==1 and airN2[0]>=50 and airN2[1]>=50 and not starting
    local selected=A_apu_state
    local entry=A_apu_entry~=lastEntry
    lastEntry=A_apu_entry
    if ground then
        if not wasGround then rollSeconds=nil end
        flightSeconds=0
        if airThrottle>.70 and both and not rollSeconds then rollSeconds=0 end
        if airThrottle<.40 then rollSeconds=nil end
    else
        if wasGround and not rollSeconds then rollSeconds=0 end
        flightSeconds=flightSeconds+dt
    end
    wasGround=ground
    if rollSeconds then rollSeconds=rollSeconds+dt end
    A_takeoff_elapsed=rollSeconds or -1
    bitSeconds=A_preflight_test==1 and ground and (bitSeconds+dt) or 0
    local request=entry and lastEntry>0 and ground and not rollSeconds
    local cancel=(entry and lastEntry<0) or airAlt>11400 or flightSeconds>=600-1e-6
        or (not ground and (airRating==2 or airRating==3 or airRating==4))
    dualSeconds=(selected==1 and both) and (dualSeconds+dt) or 0
    local elapsed=dualSeconds>=60-1e-6
    local ready=airAPU>=95 and bleed[3] and A_apu_fire~=1 and A_bleed_failed[2]==0
    local usable=not cart and bleed[1] and bleed[2] and iso[1] and iso[3] and pack[1]
        and A_pack_fault[0]==0 and A_pack_trip[0]==0 and A_pack_acm_failed[0]==0
        and not (A_upper_failed[0]==1 and A_lower_failed[0]==1)
        and A_isln_jam[0]~=1 and A_isln_jam[2]~=1 and A_isln_jam[1]~=2
        and airSupplyL>0 and airSupplyR>0
    for j=0,4 do if A_loss[j]==1 then usable=false end end
    for j=0,1 do
        if airFire[j]==1 or A_bleed_failed[j]~=0 then usable=false end
    end
    local state=NG_result(12,selected+4*bit(request)+8*bit(ground)+16*bit(both)+32*bit(elapsed)
        +64*bit(cancel)+128*bit(ready)+256*bit(usable))
    if not state then
        state=0
        if ready and not cancel then
            if request then state=both and (usable and 2 or 0) or 1
            elseif selected==2 then state=both and usable and 2 or 0
            elseif selected==1 and ground then state=both and elapsed and (usable and 2 or 0) or 1 end
        end
    end
    A_apu_state=state
    A_apu_wait=state==1 and math.max(0,60-dualSeconds) or 0
    return state==2
end

-- AMM 21-51-00-009. C1 is local to the left pack, C2 to the right.
local function schedule(j,stop,apu,active,starting,singleBleed)
    local single=(airRunning[0]==1)~=(airRunning[1]==1)
    local descent=airVvi< -300
    local wing,ground=airWing==1,airGround==1
    local ten=rollSeconds and rollSeconds<600-1e-6
    local cargo=A_cargo_fire[0]==1 or A_cargo_fire[1]==1 or A_switchStatus[2]==1
    local opposite=airADP[2-j]==1
    local test=bitSeconds>13 and (j==1 or bitSeconds<45)
    local restricted=airADP[1+j]==1 or (rollSeconds and rollSeconds<120-1e-6)
        or starting or (active and ground) or test
    local r=NG_result(8+j,bit(descent)+2*bit(singleBleed)+4*bit(apu)+8*bit(ten)
        +16*bit(wing)+32*bit(ground)+64*bit(single)+128*bit(cargo)+256*bit(opposite)
        +512*bit(restricted)+1024*bit(stop))
    if r then return r end
    if stop then return 0 end
    if cargo then return 2 end
    if restricted or (opposite and singleBleed) or (not apu and wing and ((descent and singleBleed) or single)) then return 4 end
    if not apu and (single or (singleBleed and (ground or wing))) then return 3 end
    if ten or (not apu and (descent or singleBleed)) then return 2 end
    return 1
end

local rates={197,165,113,67.5}
local function valveDemand(j,sch,apu,dt)
    local m=packMotion[j]
    if airAlt>=26000 then m.high=true elseif airAlt<24000 then m.high=false end
    local upper,lower=A_upper_failed[j]==1,A_lower_failed[j]==1
    local backup=A_ctc_backup[j]==1
    local fans=0
    for i=0,3 do
        if A_fan_failed[i]==1 or A_recirc_select[i%2]==0 or (i%2==1 and A_switchStatus[2]==1) then fans=fans+1 end
    end
    local step=backupStep(j,sch,dt)
    local r=NG_result(10+j,sch+8*bit(upper)+16*bit(lower)+32*bit(m.high)+64*bit(apu)+128*(backup and step or fans)+1024*bit(backup))
    if r then return r%4,math.floor(r/4)/2 end
    if sch==0 or (upper and lower) then return 0,0 end
    if backup then
        if lower then return 0,0 end
        -- Full-open mass flow is approximated with the highest regulated value.
        return 2,step==3 and 250 or sch==4 and 67 or 150+50*step
    end
    local valve=(upper or (not lower and m.high and not apu)) and 2 or 1
    return valve,apu and 197 or rates[sch]+(sch==1 and 33.5*fans or 0)
end

-- 21-51-00-012. Keep the measured flow continuous even on a switch
-- reversal. The two valves are alternatives, never additive sources.
local function movePack(j,dt,rate,valve,available,forceOff,ground)
    local m=packMotion[j]
    local phase
    if not available then phase="closed"
    elseif airStall==1 then phase="stall"
    elseif forceOff then phase="closed"
    elseif rate>0 then phase="open"
    elseif A_pack_fault[j]==1 or not ground then phase="protect"
    elseif not pack[j+1] then phase="dry"
    else phase="closed" end
    if phase~=m.phase then
        m.old,m.seconds,m.phase=m.flow,0,phase
        if not m.initialized and phase=="open" and not ground then m.old=rate end
        m.initialized=true
    end
    m.seconds=m.seconds+dt
    local t=m.seconds
    if phase=="open" then
        local knee=math.min(rate,math.max(60,m.old))
        if t<5 then m.flow=m.old+(knee-m.old)*t/5
        elseif t<60 then m.flow=knee+(rate-knee)*(t-5)/55
        else m.flow=rate end
        m.valve=valve
    elseif phase=="dry" then
        local knee=math.min(m.old,60)
        if t<15 then m.flow=m.old+(knee-m.old)*t/15
        elseif t<30 then m.flow=knee
        else m.flow=knee*math.max(0,(35-t)/5) end
    elseif phase=="protect" then m.flow=math.max(0,m.old-25*t)
    elseif phase=="stall" then m.flow=m.old*math.max(0,1-t/.4)
    else m.flow=0 end
    if m.flow<1e-6 then m.flow,m.valve=0,0 end
    A_flow_lbm[j],A_flow_target[j]=m.flow,rate
    A_upper_flow[j]=m.valve==1 and m.flow or 0
    A_lower_flow[j]=m.valve==2 and m.flow or 0
    return m.flow>0
end

-- FCOM 2.30 and AMM 21-31-00. Cabin pressure is an absolute-psi
-- state. Temperature and effective volume are held constant. The two
-- valve apertures and actual pack mass flows determine the pressure rate.
local function psi(ft)
    if ft>36089 then return 3.282*(math.exp((36089-ft)/20806)) end
    return 14.69595*(1-6.87535e-6*ft)^5.25588
end
local function feet(p)
    if p<3.282 then return 36089-20806*math.log(p/3.282) end
    return (1-(p/14.69595)^(1/5.25588))/6.87535e-6
end
local cpcs={}
local function resetCabin()
    local g=airGround==1
    local h=g and airAlt or airCabin
    cpcs={p=psi(h),rate=0,ground=g,time=0,speed=0,roll=false,level=0,ref=airAlt,abort=false,init=true}
    high,field,descent,land,low=airAlt,g and airAlt or 0,false,2000,airAlt
    airLandingManual,airMissing,P_ldg_turn,repeatTime=0,0,0,0
    P_landing_valid,P_warning,P_visible,P_auto_fail=0,0,0,0
    airMode,P_phase=g and 0 or 2,g and 0 or 2
    B777DR_landing_alt_val=airDestValid==1 and clamp(airDest,-1000,14000) or 2000
    for j=0,1 do
        P_drive[j],P_advisory[j],P_man_light[j]=0,0,0
        B777DR_outflow_valve_pos_status[j]=g and 1 or 0
    end
end
local function scheduleCabin(dt,alt,h,ground)
    local c=cpcs
    local spd=P_speed*1.943844
    local cruise=airCruise>0 and clamp(airCruise,0,43100) or 39000
    local minRate=P_min_rate==1
    if ground then
        if not c.ground then c.landed=true c.time=0 c.roll=false c.tested=false end
        c.time=c.time+dt
        high,field,descent,low,c.abort,c.level=alt,alt,false,alt,false,0
        if spd<20 or (minRate and math.max(P_n1[0],P_n1[1])<=60) then c.roll=false
        elseif spd>=25 and spd>c.speed and (not c.landed or airThrottle>.5) then c.roll=true c.landed=false end
        if c.landed and math.abs(h-alt)<10 then c.landed=false end
    else
        if c.ground then c.time,c.ref,c.roll=0,alt,false end
        c.time=c.time+dt
        high=math.max(high,alt)
        if math.abs(alt-c.ref)>100 then c.ref,c.level=alt,0 else c.level=c.level+dt end
        local td=P_tod==1 and airLandingManual==0
        if not descent and (high-alt>=1000 or td or (P_phase==2 and not minRate and high-alt>500 and c.time<300 and high-field<6000)) then
            descent,low=true,alt
            -- Approximate the fixed-rate flight abort envelope for a short climb.
            c.abort=P_phase==2 and not td and not minRate and c.time<300 and high-field<6000
        end
        if descent then
            low=math.min(low,alt)
            if not td and airVvi>500 and alt-low>=500 then
                high,descent,c.abort,c.level=alt,false,false,0
            end
        end
    end
    c.ground,c.speed=ground,spd
    local cruiseMode=alt>=cruise-100 or (c.level>180 and P_climb_sec<=0)
    local phase=pressResult(1,bits(ground,c.roll,c.landed,c.abort,descent,cruiseMode))
    if not phase then
        phase=ground and (c.roll and 1 or c.landed and 6 or 0)
            or (c.abort and 7 or descent and 4 or cruiseMode and 3 or 2)
    end
    P_phase=phase
    -- 21-31-00-013. Short, sequential test strokes after one minute
    -- on the ground. Stroke size and duration are simulation tuning.
    if phase~=0 or P_control==0 or c.time<60 then
        c.test=nil
    elseif not c.tested then
        c.test=(c.test or 0)+dt
        if c.test>=4 then c.tested=true c.test=nil end
    end
    P_preflight=c.test and (c.test<2 and 1 or 2) or 0
    airMode=airValves[0]+airValves[1]==0 and 5 or phase
    local fieldAlt=B777DR_landing_alt_val
    local dest=fieldAlt+((airBaro>20 and airBaro<34) and (29.92-airBaro)*1000 or 0)
    local target,rate=alt,500
    if phase==1 then
        -- The profile drawing specifies 0.1 psi, consistent with P5.
        target,rate=feet(psi(alt)+.1),300
    elseif phase==6 then
        rate=c.time>=45 and 2000 or 500
    elseif phase==7 then
        target=field
        rate=h<target and 500 or 600
    elseif phase==4 then
        -- The archived descent profile gives field +0.1593 psi, while
        -- the installed P5 placard limits touchdown to 0.11 psi. Blend
        -- to a 0.10 psi reference on final. The blend band is a tuning.
        local bias=.10+.0593*clamp((alt-dest-1500)/2000,0,1)
        target=feet(psi(dest)+bias)
        rate=h<target and 500 or (minRate and 451 or 300)
        if P_descent_sec>0 and airLandingManual==0 then
            rate=math.min(rate,math.abs(target-h)*60/P_descent_sec)
        end
    elseif phase==2 or phase==3 then
        target=math.min(8000,math.max(0,feet(psi(math.max(cruise,alt))+8.6),math.min(7950,dest)))
        if fieldAlt>8000 then target=7950 end
        rate=h>target and 300 or 500
        if phase==2 then
            if P_climb_sec>0 and airLandingManual==0 then
                rate=math.min(rate,math.abs(target-h)*60/P_climb_sec)
            elseif math.abs(airVvi)<100 and math.abs(alt-field)>1000 and h<=8000 then
                rate=0
            end
        end
    end
    -- Keep differential pressure ahead of comfort rate limits.
    if not ground then
        local floor=feet(psi(alt)+8.6)
        if h<floor then rate=math.max(rate,math.min(3500,(floor-h)*6+math.max(0,airVvi)*.45)) end
        target=math.max(target,floor)
    end
    P_schedule,P_rate_limit=target,rate
    return phase,target,rate
end
local function relief(dp)
    local port=P_port_fault==1
    local r=pressResult(6,bits(port,dp>=8.95,dp>=9.42,dp<=-.2,dp<=-.5))
    if not r then r=dp>=(port and 9.42 or 8.95) and 1 or dp<=-.5 and 3 or dp<=-.2 and 2 or 0 end
    P_positive=bit(r==1)
    P_negative=r==3 and 1 or r==2 and clamp((-dp-.2)/.3,0,1) or 0
end
local function advanceCabin(dt,alt,ground,phase,target,rate,equal)
    local c=cpcs
    local ambient=psi(alt)
    local h=feet(c.p)
    local dp=c.p-ambient
    local flow=A_flow_lbm[0]+A_flow_lbm[1]
    -- 0.0056 psi/lb and the effective exit area are simulator tuning.
    -- At very small differential the full-open valves equalize rapidly.
    local volume=.0056
    local cap=math.min(1450,820*math.sqrt(math.abs(dp)*c.p/12))
    local leak=(14+math.max(0,P_leak))*math.sqrt(math.abs(dp)/8.6)
    local command=clamp((target-h)*5,-rate,rate)
    local pounds=(psi(h+command/60)-c.p)*60/volume
    local total=clamp((flow-leak-pounds)/math.max(1,cap),0,2)
    if dp<=0 then total=command>0 and 2 or 0 end
    local vent=phase==0 or (phase==6 and (math.abs(h-alt)<10 or math.abs(dp)<.05))
    local limit=h>11000 and not ground
    P_limiter=bit(limit and P_control~=0)
    local pos=B777DR_outflow_valve_pos_status
    local key=math.floor(total*1000+.5)
    local split=pressResult(7,key+2048*bit(equal))
    if not split then split=math.max(key-1000,equal and math.floor((key+1)/2) or math.floor((key+2)/5)) end
    local forward=split/1000
    local autoTime=8
    for j=0,1 do
        local a=action(j,limit,vent)
        local want,travel=pos[j],autoTime
        if a==1 or a==2 then
            want=a==1 and 1 or 0
            travel=(P_min_rate==1 or P_legacy_motor[j]==1) and 27 or 15
        elseif a==3 then
            if P_authority[1-j]==0 then want=clamp(total-pos[1-j],0,1)
            else want=clamp(j==0 and forward or total-forward,0,1) end
        elseif a==4 then want=0
        elseif a==5 then
            want=1
            if P_preflight==j+1 and c.test%2<1 then want=.90 end
        end
        P_command[j]=want
        if c.init and not ground and a==3 then pos[j]=want end
        pos[j]=clamp(pos[j]+clamp(want-pos[j],-dt/travel,dt/travel),0,1)
        P_outflow[j]=cap*pos[j]*(dp>=0 and 1 or -1)
    end
    c.init=false
    relief(dp)
    local loss=P_outflow[0]+P_outflow[1]+(dp>=0 and leak or -leak)
    local nextP=c.p+(flow-loss)*volume*dt/60
    if P_positive==1 then nextP=math.min(nextP,c.p)-math.min(.3*dt,math.max(0,dp-(P_port_fault==1 and 9.42 or 8.95))) end
    if P_negative>0 then nextP=math.max(nextP,c.p)+math.min(-dp,1.5*P_negative*dt) end
    if dp>0 and nextP<ambient then nextP=ambient end
    if dp<0 and nextP>ambient and flow==0 then nextP=ambient end
    if vent and P_authority[0]+P_authority[1]>0 and pos[0]+pos[1]>.95 and math.abs(dp)<.05 then
        -- The low-pressure outflow curve alone leaves a small equilibrium
        -- offset after landing. Continue venting at the landing rate.
        nextP=psi(h+clamp(alt-h,-rate*dt/60,rate*dt/60))
    end
    c.p=clamp(nextP,1,18)
    local v=(feet(c.p)-h)*60/dt
    c.rate=c.rate+(v-c.rate)*(1-math.exp(-dt/1.5))
end
function updateCabin(dt)
    if dt<=0 then return end
    if P_ldg_turn~=0 and airLandingManual==1 then
        repeatTime=repeatTime+dt
        while repeatTime>=.35 do
            land=clamp(land+(math.abs(P_ldg_turn)==1 and 100*P_ldg_turn or 250*P_ldg_turn),-1000,14000)
            repeatTime=repeatTime-.35
        end
    end
    local ground=airGround==1
    local valid=airLandingManual==1 or (airDestValid==1 and airDest>=-1000 and airDest<=14000)
    P_landing_valid=bit(valid)
    airMissing=bit(not ground and not valid)
    B777DR_landing_alt_val=airLandingManual==1 and land or (valid and airDest or 2000)
    local c=cpcs
    local equal=channels()
    local alt=clamp(airAlt,-2500,55000)
    if P_external==1 then c.p=psi(airCabin) c.rate=P_measured_vvi end
    local phase,target,rate=scheduleCabin(dt,alt,feet(c.p),ground)
    -- Integrate fast transients at bounded steps even on slower callbacks.
    local n=math.max(1,math.ceil(dt*10))
    for i=1,n do advanceCabin(dt/n,alt,ground,phase,target,rate,equal) end
    if P_external==1 then c.p=psi(airCabin) c.rate=P_measured_vvi end
    P_cabin_ft,P_cabin_fpm,P_delta=feet(c.p),c.rate,c.p-psi(alt)
    if P_external==1 then P_cabin_ft=airCabin end
    indications(P_cabin_ft,P_delta,valid,phase)
    -- X-Plane exposes one altitude and one rate actuator. Project the
    -- combined response, keeping independent valve positions in the model.
    airCabinTarget=P_cabin_ft
    airCabinRate=clamp(math.max(math.abs(c.rate),math.abs(airCabin-P_cabin_ft)*6),1,25000)
end

-- ATA 30. Datarefs belong to the XLua namespace and are zero based.
I_engine_ice=find_dataref("Strato/777/air/ice/engine_ice")
I_wing_ice=find_dataref("Strato/777/air/ice/wing_ice")
I_engine_caution=find_dataref("Strato/777/air/ice/engine_caution")
I_wing_advisory=find_dataref("Strato/777/air/ice/wing_advisory")
I_hot_advisory=find_dataref("Strato/777/air/ice/hot_advisory")
I_takeoff_inhibit=find_dataref("Strato/777/air/ice/takeoff_inhibit")
I_inhibited=find_dataref("Strato/777/air/ice/inhibited")
I_wing_command=find_dataref("Strato/777/air/ice/wing_command")
I_wing_fault=find_dataref("Strato/777/air/ice/wing_fault")
I_flight_seconds=find_dataref("Strato/777/air/ice/flight_seconds")
I_tat_heat=find_dataref("Strato/777/air/ice/tat_heat")
I_tat_fail=find_dataref("Strato/777/air/ice/tat_fail")
I_bleed_c=find_dataref("Strato/777/air/ice/bleed_c")
I_autoslat=find_dataref("Strato/777/air/ice/autoslat")
I_wing_hold=find_dataref("Strato/777/air/ice/wing_hold")
I_detector_fail=find_dataref("Strato/777/air/ice/detector_fail")
I_detector_stuck=find_dataref("Strato/777/air/ice/detector_stuck")
I_detector_bad=find_dataref("Strato/777/air/ice/detector_bad")
I_cycles=find_dataref("Strato/777/air/ice/cycles")
I_frequency=find_dataref("Strato/777/air/ice/frequency")
I_heater_seconds=find_dataref("Strato/777/air/ice/heater_seconds")
I_sensor_override=find_dataref("Strato/777/air/ice/sensor_override")
I_eai_fault=find_dataref("Strato/777/air/ice/eai_fault")
I_eai_leak=find_dataref("Strato/777/air/ice/eai_leak")
I_eai_loss=find_dataref("Strato/777/air/ice/eai_loss")
I_eai_low=find_dataref("Strato/777/air/ice/eai_low")
I_eai_command=find_dataref("Strato/777/air/ice/eai_command")
I_eai_disagree=find_dataref("Strato/777/air/ice/eai_disagree")
I_approach_idle=find_dataref("Strato/777/air/ice/approach_idle")
I_full_open=find_dataref("Strato/777/air/ice/full_open")
I_wai_fault=find_dataref("Strato/777/air/ice/wai_fault")
I_wai_disagree=find_dataref("Strato/777/air/ice/wai_disagree")
I_whcu_fail=find_dataref("Strato/777/air/ice/whcu_fail")
I_backup_fail=find_dataref("Strato/777/air/ice/backup_fail")
I_backup_switch=find_dataref("Strato/777/air/ice/backup_switch")
I_backup=find_dataref("Strato/777/air/ice/backup")
I_aoa_fail=find_dataref("Strato/777/air/ice/aoa_fail")
I_aoa_heat=find_dataref("Strato/777/air/ice/aoa_heat")
I_wiper_select=find_dataref("Strato/777/air/ice/wiper_select")
I_wiper_fail=find_dataref("Strato/777/air/ice/wiper_fail")
I_wiper_mode=find_dataref("Strato/777/air/ice/wiper_mode")
I_wiper_cycles=find_dataref("Strato/777/air/ice/wiper_cycles")
I_wiper_angle=find_dataref("Strato/777/air/ice/wiper_angle")
I_selector=find_dataref("Strato/777/air/ice/selector")
I_pitot_fail=find_dataref("Strato/777/air/ice/pitot_fail")
I_pitot_demand=find_dataref("Strato/777/air/ice/pitot_demand")
I_pitot_heat=find_dataref("Strato/777/air/ice/pitot_heat")
I_window_select=find_dataref("Strato/777/air/ice/window_select")
I_window_fail=find_dataref("Strato/777/air/ice/window_fail")
I_window_hot=find_dataref("Strato/777/air/ice/window_hot")
I_window_inop=find_dataref("Strato/777/air/ice/window_inop")
I_window_light=find_dataref("Strato/777/air/ice/window_light")
I_window_enabled=find_dataref("Strato/777/air/ice/window_enabled")
I_window_power=find_dataref("Strato/777/air/ice/window_power")
I_sensor_fail=find_dataref("Strato/777/air/ice/sensor_fail")
I_pane_c=find_dataref("Strato/777/air/ice/pane_c")
I_pane_power=find_dataref("Strato/777/air/ice/pane_power")
I_input=find_dataref("Strato/777/native/v1/ice_in")
I_output=find_dataref("Strato/777/native/v1/ice_out")
I_delta=find_dataref("sim/flightmodel/failures/ice_delta")
I_ias=find_dataref("sim/flightmodel/position/indicated_airspeed")
I_lmain=find_dataref("Strato/777/cockpit/elec/left_main_bus_volts")
I_lxfr=find_dataref("Strato/777/cockpit/elec/left_xfr_bus_volts")
I_rmain=find_dataref("Strato/777/cockpit/elec/right_main_bus_volts")
I_rxfr=find_dataref("Strato/777/cockpit/elec/right_xfr_bus_volts")
I_dc=find_dataref("Strato/777/electrical/main_dc")
I_instruments=find_dataref("Strato/777/electrical/instruments")
I_idle=find_dataref("sim/cockpit2/engine/actuators/idle_speed")
I_wiper=find_dataref("sim/cockpit2/switches/wiper_speed_switch")
I_glass=find_dataref("sim/cockpit2/ice/ice_window_heat_on_window")
I_detect=find_dataref("sim/cockpit2/ice/ice_detect_on")
I_pitotL=find_dataref("sim/cockpit2/ice/ice_pitot_heat_on_pilot")
I_pitotR=find_dataref("sim/cockpit2/ice/ice_pitot_heat_on_copilot")
I_pitotC=find_dataref("sim/cockpit2/ice/ice_pitot_heat_on_standby")
I_aoaL=find_dataref("sim/cockpit2/ice/ice_AOA_heat_on")
I_aoaR=find_dataref("sim/cockpit2/ice/ice_AOA_heat_on_copilot")
I_tat=find_dataref("sim/cockpit2/ice/ice_TAT_heat_on")
I_surfL=find_dataref("sim/cockpit2/ice/ice_surfce_heat_left_on")
I_surfR=find_dataref("sim/cockpit2/ice/ice_surfce_heat_right_on")
I_hotL=find_dataref("sim/cockpit2/ice/ice_surface_hot_bleed_air_left_on")
I_hotR=find_dataref("sim/cockpit2/ice/ice_surface_hot_bleed_air_right_on")
I_failDetect=find_dataref("sim/operation/failures/rel_ice_detect")
I_failInL=find_dataref("sim/operation/failures/rel_ice_inlet_heat")
I_failInR=find_dataref("sim/operation/failures/rel_ice_inlet_heat2")
I_failWL=find_dataref("sim/operation/failures/rel_ice_surf_heat")
I_failWR=find_dataref("sim/operation/failures/rel_ice_surf_heat2")
I_failLF=find_dataref("sim/operation/failures/rel_ice_window_heat")
I_failRF=find_dataref("sim/operation/failures/rel_ice_window_heat_cop")
I_failLS=find_dataref("sim/operation/failures/rel_ice_window_heat_l_side")
I_failRS=find_dataref("sim/operation/failures/rel_ice_window_heat_r_side")
I_failPL=find_dataref("sim/operation/failures/rel_ice_pitot_heat1")
I_failPR=find_dataref("sim/operation/failures/rel_ice_pitot_heat2")
I_failPC=find_dataref("sim/operation/failures/rel_ice_pitot_heat_stby")
I_failAL=find_dataref("sim/operation/failures/rel_ice_AOA_heat")
I_failAR=find_dataref("sim/operation/failures/rel_ice_AOA_heat2")
I_failT=find_dataref("sim/operation/failures/rel_ice_TAT_heat")
I_failWipL=find_dataref("sim/operation/failures/rel_wiper1")
I_failWipR=find_dataref("sim/operation/failures/rel_wiper2")

-- Same exact snapshot contract as the other NextGen channels. On any
-- transition use the matching local rules until the plugin catches up.
function iceResult(i,k)
    local request=k+1
    if I_input[i]~=request then I_input[i]=request end
    local value=I_output[i]-request*4096-1
    if value>=0 and value<4095 and value%1==0 then return value end
end

local iceState={}
for k,name in ipairs({"wing","engine_l","engine_r"}) do
    local i=k-1
    airCommand("ice/"..name.."_dec",function() I_selector[i]=math.max(0,I_selector[i]-1) end)
    airCommand("ice/"..name.."_inc",function() I_selector[i]=math.min(2,I_selector[i]+1) end)
end
for k,name in ipairs({"l_side","l_fwd","r_fwd","r_side"}) do
    local i=k-1
    airCommand("ice/window_"..name,function() I_window_select[i]=1-I_window_select[i] end)
end

local function initializeIce()
    -- An airborne reload has no observed liftoff. Don't create a spurious inhibit.
    I_flight_seconds=airGround==1 and 0 or 600
    I_wing_hold,I_bleed_c=0,180
    for j=0,2 do I_selector[j]=1 end
    for j=0,3 do I_window_select[j]=1 end
    for j=0,5 do I_pane_c[j]=clamp(airOAT,-55,37) end
    for j=0,1 do
        local old=iceState[j]
        if old and old.saved~=nil then I_idle[j]=old.saved end
        iceState[j]={age=0,load=0,timeout=false,heat=0,eai=0,wai=0,loss=false,
            eTime=0,wTime=0,phase=0,elapsed=0,mode=0,last=I_wiper[1-j],groundTime=0}
        I_cycles[j],I_backup_switch[j]=0,1
        I_wiper_select[j],I_wiper_cycles[j]=I_wiper[1-j],0
    end
end

-- AMM 30-81-00. Two vibrating probes, each with its own heater and
-- timeout latch. Positive ice_delta is a proxy for accretion on the probe,
-- not the residual amount of wing ice, which can persist in clear air.
local function detector(j,dt,power,ground)
    local m=iceState[j]
    local wet=I_sensor_override[j]>0 or (I_sensor_override[j]==0 and I_delta>0)
    if not power then m.timeout=false end
    local bad=not power or m.timeout or I_detector_fail[j]==1 or I_failDetect==6
    if ground or bad then
        m.load,m.age,m.heat,I_cycles[j]=0,0,0,0
    else
        local left=dt
        while left>1e-8 do
            local step=math.min(.1,left)
            left=left-step
            m.age=wet and 0 or m.age+step
            if m.age>180+1e-6 then I_cycles[j],m.load=0,0 end
            if m.heat>0 then
                m.heat=m.heat+step
                if m.heat>=25-1e-6 then
                    m.timeout,bad,m.heat,m.load,I_cycles[j]=true,true,0,0,0
                    break
                elseif m.heat>=6-1e-6 and I_detector_stuck[j]==0 then
                    I_cycles[j]=math.min(10,I_cycles[j]+1)
                    m.heat,m.load=0,0
                end
            elseif wet then
                -- Simulated two-second pickup, then six-second deice.
                m.load=math.min(1,m.load+step/2)
                if m.load>=1-1e-6 then m.heat=1e-8 end
            end
        end
    end
    I_frequency[j]=40000-134*m.load
    I_heater_seconds[j],I_detector_bad[j]=m.heat,bit(bad)
    local prolonged=m.heat>=15-1e-6
    local result=iceResult(j,I_cycles[j]+16*bits(prolonged,bad,ground))
    if result then return NG_flag(result,1),NG_flag(result,2) end
    return not bad and not ground and (I_cycles[j]>=2 or prolonged),
           not bad and not ground and I_cycles[j]>=10
end

-- Travel and disagreement persistence are simulation response times.
local function stroke(fraction,target,dt)
    return clamp(fraction+(target and 1 or -1)*dt,0,1)
end
local function cowl(j,dt,detected)
    local m=iceState[j]
    local sel=I_selector[j+1]
    if sel~=0 and sel~=1 and sel~=2 then sel=3 end
    if I_eai_leak[j]==1 then m.loss=true elseif sel==0 then m.loss=false end
    I_eai_loss[j]=bit(m.loss)
    local start=B777DR_starter_valve_status[j]==1
    local noDC=airPowerReady==1 and I_instruments[j]<18
    -- The GE cowl source is upstream of the pneumatic manifold PRSOV.
    local source=airRunning[j]==1 and airN2[j]>=50
    local low=I_eai_low[j]==1
    local jam=I_eai_fault[j]==1 or (j==0 and I_failInL==6) or (j==1 and I_failInR==6)
    local blind=I_sensor_fail[2*j]==1 and I_sensor_fail[2*j+1]==1
    local result=iceResult(2+j,sel+4*bits(detected,start,m.loss,noDC,source,low,jam,blind))
    local cmd,open,idle,caution,full
    if result then
        cmd,open,idle=NG_flag(result,1),NG_flag(result,2),NG_flag(result,4)
        caution,full=NG_flag(result,8),NG_flag(result,16)
    else
        cmd=(sel==2 or (sel~=0 and detected)) and not (start or m.loss or noDC)
        open=cmd and source and not (low or jam)
        idle,caution,full=sel==2 or cmd,sel==0 and detected,open and blind
    end
    I_eai_command[j],I_approach_idle[j],I_full_open[j]=bit(cmd),bit(idle),bit(full)
    if idle then
        if m.saved==nil then m.saved=I_idle[j] end
        I_idle[j]=1
    elseif m.saved~=nil then
        I_idle[j],m.saved=m.saved,nil
    end
    m.eai=stroke(m.eai,open,dt)
    local flowing=m.eai>=.5 and source and not low
    m.eTime=cmd and not flowing and m.eTime+dt or 0
    I_eai_disagree[j]=bit(m.eTime>=2-1e-6 and source)
    B777DR_engine_anti_ice_valves_status[j]=2*bit(flowing)
    airIce[j]=bit(flowing)
    return caution
end

-- AMM 30-11-00. Request pneumatic routing before solving the manifold.
-- Retain AUTO for the control card delay after the detector signal drops.
local function wingRequest(dt,ground,starting)
    local sel=I_selector[0]
    if sel~=0 and sel~=1 and sel~=2 then sel=1 end
    I_flight_seconds=ground and 0 or math.min(600,I_flight_seconds+dt)
    if I_wing_ice==1 and sel==1 then I_wing_hold=180
    elseif ground or sel~=1 or (I_detector_bad[0]==1 and I_detector_bad[1]==1) then I_wing_hold=0
    else I_wing_hold=math.max(0,I_wing_hold-dt) end
    local demand=I_wing_ice==1 or I_wing_hold>1e-6
    local warm=airTAT>10 and I_flight_seconds<300-1e-6
    local takeoff=airRating==1 and I_flight_seconds<600-1e-6
    local slats=I_autoslat==1 or airStall==1
    local pump=airADP[1]==1 or airADP[2]==1
    local cold=I_bleed_c<93
    local noDC=airPowerReady==1 and I_dc[1]<18
    local result=iceResult(4,sel+4*bits(demand,ground,warm,takeoff,slats,pump,starting,cold,noDC))
    local to=warm or (sel==1 and takeoff)
    local inhibit=ground or to or slats or pump or starting or cold or noDC
    local cmd=(sel==2 or (sel==1 and demand)) and not inhibit
    local alert=demand and (sel==0 or to)
    if result then
        cmd,alert=NG_flag(result,1),NG_flag(result,2)
        inhibit,to=NG_flag(result,4),NG_flag(result,8)
    end
    I_wing_command,I_inhibited=bit(cmd),bit(inhibit)
    I_takeoff_inhibit=bit(to and not ground)
    I_wing_advisory=bit(alert and I_wing_ice==1)
end

local function wingValves(available,dt)
    local cmd=I_wing_command==1
    local l=I_wai_fault[0]==1 or I_failWL==6
    local r=I_wai_fault[1]==1 or I_failWR==6
    local result=iceResult(5,bits(cmd,available[0],available[1],l,r))
    local open=cmd and available[0] and available[1] and not (l or r)
    if result then open=NG_flag(result,1) end
    for j=0,1 do
        local m=iceState[j]
        local failed=cmd and (not available[j] or (j==0 and l) or (j==1 and r))
        if result then failed=NG_flag(result,2^(1+j)) end
        m.wai=stroke(m.wai,open,dt)
        m.wTime=failed and m.wTime+dt or 0
        I_wai_disagree[j]=bit(m.wTime>=2-1e-6)
        B777DR_wing_anti_ice_valves_status[j]=2*bit(m.wai>=.5 and available[j])
    end
    I_wing_fault=math.max(I_wai_disagree[0],I_wai_disagree[1])
    local heat=bit(B777DR_wing_anti_ice_valves_status[0]==2 and B777DR_wing_anti_ice_valves_status[1]==2)
    airWing=heat
    I_surfL,I_surfR,I_hotL,I_hotR=heat,heat,heat,heat
end

-- WHCU L feeds L1 and R2/R3, WHCU R feeds R1 and L2/L3.
-- P5 switch order is not the simulator's L1,R1,L side,R side order.
local glassIndex={[0]=2,0,1,3}
local panes={[0]={2,3},{0},{1},{4,5}}
local function heatWindows(dt,ground,main,xfr)
    local faults={[0]=I_failLS,I_failLF,I_failRF,I_failRS}
    for j=0,1 do
        local m=iceState[j]
        m.groundTime=ground and (main[j] or xfr[j]) and m.groundTime+dt or 0
    end
    for i=0,3 do
        local fwd=i==1 or i==2
        local j=(i==1 or i==3) and 0 or 1
        local selected=I_window_select[i]==1
        local feed=(fwd and xfr[j]) or (not fwd and main[j])
        local control=I_whcu_fail[j]==0
        local failed=I_window_fail[i]==1 or faults[i]==6
        local hot=I_window_hot[i]==1
        local backup=I_backup_switch[j]==1
        local backFail=I_backup_fail[j]==1
        local reduced=ground and iceState[j].groundTime<240-1e-6
        local result=iceResult(6+i,bits(selected,feed,control,failed,hot,fwd,backup,xfr[j],backFail,reduced))
        local primary=selected and feed and control and not (failed or hot)
        local fog=fwd and not primary and backup and control and xfr[j] and not (hot or backFail)
        if result then primary,fog,reduced=NG_flag(result,1),NG_flag(result,2),NG_flag(result,4) end
        I_window_enabled[i],I_window_inop[i]=bit(primary),bit(not primary)
        I_window_light[i]=bit((airPowerReady~=1 or airBattery>18) and (airTest==1 or not primary))
        if fwd then I_backup[j]=bit(fog) end
        -- Feedback, reduced ground power and independent panes. Thermal
        -- targets/gains are estimates. Backup defog is not exterior anti-ice.
        local peak=0
        for _,k in ipairs(panes[i]) do
            local t=I_pane_c[k]
            local target=fwd and primary and 37 or 24
            local duty=(primary or fog) and clamp((target-t)/6,0,reduced and .5 or 1) or 0
            local ambient=clamp(airTAT,-65,55)
            local gain=fwd and primary and 1.4 or .8
            I_pane_c[k]=t+(ambient+gain*duty*180-t)*(1-math.exp(-dt/180))
            I_pane_power[k]=duty
            peak=math.max(peak,duty)
        end
        I_window_power[i]=peak
        I_glass[glassIndex[i]]=bit(primary and peak>0)
    end
end

local function heatProbes(ground,main,xfr)
    local air=not ground
    local running=airRunning[0]==1 or airRunning[1]==1
    local result=iceResult(10,bits(air,running,I_ias>=50,I_ias>50))
    local level=(air or I_ias>=50) and 2 or running and 1 or 0
    local vane=air or running or I_ias>50
    if result then level,vane,air=result%4,NG_flag(result,4),NG_flag(result,8) end
    local failed={[0]=I_failPL,I_failPC,I_failPR}
    local feeds={[0]=xfr[0],xfr[0] or xfr[1],xfr[1]}
    for j=0,2 do
        I_pitot_heat[j]=feeds[j] and failed[j]~=6 and I_pitot_fail[j]==0 and level or 0
    end
    I_pitotL,I_pitotC,I_pitotR=bit(I_pitot_heat[0]>0),bit(I_pitot_heat[1]>0),bit(I_pitot_heat[2]>0)
    I_aoa_heat[0]=bit(main[0] and vane and I_aoa_fail[0]==0 and I_failAL~=6)
    I_aoa_heat[1]=bit(main[1] and vane and I_aoa_fail[1]==0 and I_failAR~=6)
    I_aoaL,I_aoaR=I_aoa_heat[0],I_aoa_heat[1]
    I_tat_heat=bit(main[0] and air and I_tat_fail==0 and I_failT~=6)
    I_tat=I_tat_heat
    I_pitot_demand=level
end

-- AMM 30-42. Native rain clearing is limited to the ACF's speeds.
-- Keep P5 on its detent through intermittent pauses and electrical loss.
local function wipers(j,dt)
    local m=iceState[j]
    local slot=1-j -- existing aircraft uses F/O first
    if I_wiper[slot]~=m.last then I_wiper_select[j]=I_wiper[slot] end
    local sel=clamp(math.floor(I_wiper_select[j]+.5),0,3)
    local dc=airPowerReady~=1 or I_dc[j]>18
    local fault=I_wiper_fail[j]==1 or (j==0 and I_failWipL==6) or (j==1 and I_failWipR==6)
    local mode=iceResult(11+j,sel+4*bits(dc,fault)) or (dc and not fault and sel or 0)
    if m.mode~=mode then m.elapsed,m.phase=0,0 end
    m.mode,I_wiper_mode[j]=mode,mode
    local speed=mode==3 and 250/60 or 160/60
    local drive=mode
    if mode==1 then
        local before=m.elapsed
        m.elapsed=(before+dt)%7
        if m.elapsed<before then m.phase=0 end
        if m.elapsed<.5 then drive=3 else drive=0 end
        m.phase=math.min(1,m.phase+dt*speed)
        if before<1/speed and before+dt>=1/speed then I_wiper_cycles[j]=I_wiper_cycles[j]+1 end
    elseif mode>1 then
        local total=m.phase+dt*speed
        I_wiper_cycles[j]=I_wiper_cycles[j]+math.floor(total+1e-8)
        m.phase=math.max(0,total-math.floor(total+1e-8))
    end
    I_wiper_angle[j]=37.5*(1-math.cos(2*math.pi*m.phase))
    I_wiper[slot],m.last=drive,drive
end

function updateIce(dt,starting)
    local g=airGround==1
    local unbound=airPowerReady~=1
    local main={[0]=unbound or I_lmain>90,unbound or I_rmain>90}
    local xfr={[0]=unbound or I_lxfr>90,unbound or I_rxfr>90}
    local el,wl=detector(0,dt,main[0],g)
    local er,wr=detector(1,dt,main[1],g)
    I_engine_ice,I_wing_ice=bit(el or er),bit(wl or wr)
    I_detect=bit(not g and (I_detector_bad[0]==0 or I_detector_bad[1]==0))
    local left=cowl(0,dt,el or er)
    local right=cowl(1,dt,el or er)
    I_engine_caution=bit(left or right)
    local manual=I_selector[0]==2 or I_selector[1]==2 or I_selector[2]==2
    I_hot_advisory=bit(not g and airTAT>10 and manual and I_engine_ice==0 and I_wing_ice==0)
    wingRequest(dt,g,starting)
    heatWindows(dt,g,main,xfr)
    heatProbes(g,main,xfr)
    for j=0,1 do wipers(j,dt) end
end

function flight_start()
    initializeIce()
    initializePacks()
    A_recirc_select[0],A_recirc_select[1],A_reset_pressed=1,1,0
    resetCabin()
    A_ready=0
    hold,previousStart,cruiseGain=0,false,0
    for i=1,3 do iso[i]=true bleed[i]=true end
    for i=0,4 do A_loss[i]=0 end
    for i=0,1 do
        pack[i+1],trim[i+1],manual[i]=true,true,0
        A_temp_selector[i]=24
        A_pack_fault[i],A_trim_fault[i],A_cargo_high[i]=0,0,0
        airValves[i]=1
        B777DR_duct_press[i],A_hyd_duct_press[i]=0,0
    end
    for i=0,8 do B777DR_zone_temps_status[i]=i<7 and 22 or 7 end
end

-- AMM 21-52-00-018. Linear interpolation between the published examples.
local function bypassLimit(alt)
    local t=clamp(alt/10000,0,3)
    if t<=1 then return 2-6*t end
    if t<=2 then return -4-4*(t-1) end
    return -8-3*(t-2)
end

-- XTLua owns dynamic state. These equivalent rules take over when a
-- new key has not yet reached the native flight loop.
local function engineSource(j,starting,cart,isolated)
    local selected=bleed[j+1]
    local ready=airRunning[j]==1 and airN2[j]>=50
    local fault=A_bleed_failed[j]~=0
    local fire=airFire[j]==1
    local result=NG_result(6+j,bit(selected)+2*bit(ready)+4*bit(starting)+8*bit(cart)
        +16*bit(fault)+32*bit(isolated)+64*bit(fire))
    if result then return NG_flag(result,1),NG_flag(result,2) end
    return selected and ready and not starting and not cart and not isolated and not fault and not fire,
        not selected or fault or fire
end

local function isolation(j,blocked,join)
    local selected=iso[j+1]
    local stuck=A_isln_jam[j]
    local result=NG_result(j,bit(selected)+2*bit(blocked)+4*bit(join)+8*bit(stuck==1)+16*bit(stuck==2))
    if result then return NG_flag(result,2),NG_flag(result,4),NG_flag(result,8) end
    local command=selected and not blocked and (j~=1 or join)
    local open=stuck==2 or (command and stuck~=1)
    return open,open~=command,not open and (not selected or blocked or command)
end

local function manifold(source,v,customer)
    local key=0
    for j=0,3 do key=key+2^j*(bit(source[j])+128*bit(customer[j])) end
    for j=0,2 do key=key+16*2^j*bit(v[j]) end
    local result=NG_result(3,key)
    if result then
        for j=0,3 do A_segment[j]=bit(NG_flag(result,2^j)) end
        for j=0,2 do A_isln_flow[j]=bit(NG_flag(result,16*2^j)) end
        return
    end
    local function scan(j,dir)
        local supply,load=source[j],customer[j]
        while v[dir>0 and j or j-1] do
            j=j+dir
            supply,load=supply or source[j],load or customer[j]
        end
        return supply,load
    end
    for j=0,3 do A_segment[j]=bit(scan(j,-1) or scan(j,1)) end
    for j=0,2 do
        local a,b=scan(j,-1)
        local c,d=scan(j+1,1)
        A_isln_flow[j]=bit(v[j] and ((a and not c and d) or (c and not a and b)))
    end
end

local function packState(j,available,inhibit,warm,peer)
    local selected,trimOn=pack[j+1],trim[j+1]
    local fault,degraded,trimFault=A_pack_fault[j]==1,A_pack_acm_failed[j]==1,A_trim_fault[j]==1
    local key=bit(selected)+2*bit(available)+4*bit(inhibit)+8*bit(fault)+16*bit(degraded)
        +32*bit(warm)+64*bit(peer)+128*bit(trimOn)+256*bit(trimFault)
    local r=NG_result(4+j,key)
    if r then return NG_flag(r,1),NG_flag(r,2),NG_flag(r,4),NG_flag(r,8),NG_flag(r,16) end
    local standby=selected and degraded and not fault
    local running=selected and available and not fault and not inhibit and not (standby and warm and peer)
    return running,standby,running and trimOn and not trimFault,not running,not trimOn or trimFault
end

-- First-order simulated thermal response. Response times, cruise bias
-- and loss-of-conditioning drift are tunings, not measured aircraft data.
airTAT=find_dataref("sim/cockpit2/temperature/outside_air_LE_temp_degc")
local function temperatures(dt)
    local zone,target=B777DR_zone_temps_status,B777DR_zone_temps_target
    local p,t=B777DR_pack_valves_status,B777DR_trim_air_valves_status
    local any=p[0]==2 or p[1]==2
    -- A pressure hold during an intermediate level segment is independent
    -- of the existing temperature bias at planned cruise altitude.
    local atCruise=airAlt>=(airCruise>0 and airCruise or 39000)-250
    if atCruise and P_phase==3 then cruiseGain=math.min(1,cruiseGain+dt/3600)
    elseif P_phase==4 or airGround==1 then cruiseGain=math.max(0,cruiseGain-dt/900) end
    target[9]=clamp(A_temp_selector[1],18,29)
    target[0]=clamp(A_temp_selector[0],18,29)
    local sum=target[0]
    for j=1,6 do
        target[j]=clamp(target[9]+clamp(A_zone_offset[j-1],-6,6)+cruiseGain,18,29)
        sum=sum+target[j]
    end
    local common=t[0]~=2 or t[1]~=2
    for j=0,6 do
        local aim=common and sum/7 or target[j]
        if not any then aim=clamp(airOAT,5,40) end
        local tau=not any and 1800 or (j==0 and 120 or 360)
        zone[j]=aim+(zone[j]-aim)*math.exp(-dt/tau)
    end
    for j=7,8 do
        target[j]=A_cargo_high[j-7]==1 and 21 or 7
        local heat=A_segment[1]==1 and airTAT<target[j] and A_switchStatus[2]~=1 and A_switchStatus[16+j-7]~=1
        local aim=heat and target[j] or clamp(airTAT,4,32)
        zone[j]=aim+(zone[j]-aim)*math.exp(-dt/(heat and 420 or 3600))
    end
    A_fd_trim=t[0]==2 and clamp(.5+(target[0]-zone[0])*.12,0,1) or 0
    t[2]=A_fd_trim
end

function updateDucts(dt)
    local s=B777DR_starter_valve_status
    local ground=airGround==1
    local starting=s[0]==1 or s[1]==1
    local cart=ground and airCart==1
    local function light(on)
        return bit((airPowerReady~=1 or airBattery>18) and (airTest==1 or on))
    end
    -- Protect a leaking section. Cooling removes the caution, but keeps
    -- the section isolated until ground maintenance clears the loss.
    for i=0,4 do if A_leak[i]==1 then A_loss[i]=1 end end
    for j=0,1 do protectPack(j,dt) end
    for i=0,3 do if A_fan_trip[i]==1 then A_fan_failed[i]=1 end end
    local special=manageTakeoff(dt,ground,starting,cart)
    updateIce(dt,starting)
    local body=A_loss[1]==1
    local active,open={},{}
    for j=0,1 do
        local on,alert=engineSource(j,s[j]==1,cart,(j==0 and special) or A_loss[2*j]==1 or A_loss[3+j]==1)
        active[j]=on
        airEngineValve[j]=bit(on)
        A_bleed_alert[j]=bit(alert)
        A_bleed_off_light[j]=light(not on)
        B777DR_bleed_valves_status[j]=2*bit(on)
        if A_pack_trip[j]==1 or (A_upper_failed[j]==1 and A_lower_failed[j]==1) then A_pack_fault[j]=1 end
        if A_trim_trip[j]==1 then A_trim_fault[j]=1 end
    end
    A_apu_running=bit(airAPU>=95)
    A_ground_air=bit(cart)
    local apuFailed=body or A_apu_fire==1 or A_bleed_failed[2]~=0
    local dual=active[0] and active[1]
    local apu=bleed[3] and not apuFailed and not cart and airAlt<=22000 and airAPU>=95 and (starting or not dual)
    airApuValve=bit(apu)
    A_bleed_alert[2]=bit(not bleed[3] or A_apu_fire==1 or A_bleed_failed[2]~=0)
    A_bleed_off_light[2]=light(apuFailed)
    B777DR_bleed_valves_status[2]=2*bit(apu)
    for j=0,2 do
        local valve,fault,closed=isolation(j,body or A_loss[j]==1,not special and (starting or not dual))
        open[j]=valve
        airIsoSwitch[j],airBleedSwitch[j]=bit(iso[j+1]),bit(bleed[j+1])
        airIso[j]=bit(valve)
        A_isln_failed[j]=bit(fault)
        A_isln_closed_light[j]=light(closed)
    end
    -- X-Plane projects three isolation valves onto two actuators.
    airLeft,airRight=bit(open[0]),bit(open[2] and open[1])
    -- AMM 21-51-00-009. Hold for the second engine after the first
    -- ground start. Release when both are running or the timer expires.
    if starting and not previousStart and ground then hold=120 end
    previousStart=starting
    if not ground or (not starting and airRunning[0]==1 and airRunning[1]==1) then hold=0 end
    local inhibit=airStall==1 or (ground and (starting or hold>0))
    hold=math.max(0,hold-dt)
    A_start_hold,A_airflow_inhibit=hold,bit(inhibit)
    local function load(j)
        return s[j]==1 or I_wing_command==1 or (not (special and j==1) and pack[j+1] and not inhibit and A_pack_fault[j]==0)
    end
    manifold({[0]=active[0],apu or cart,cart,active[1]},open,
        {[0]=load(0),airADP[1]==1 or s[2]==1,airADP[2]==1,load(1)})
    local supply={[0]=airSupplyL,airSupplyR}
    local available,normal={},{}
    for j=0,1 do
        available[j]=A_segment[3*j]==1 and supply[j]>0
        normal[j]=available[j] and not (special and j==1) and pack[j+1] and not inhibit and A_pack_fault[j]==0 and A_pack_acm_failed[j]==0
    end
    wingValves(available,dt)
    local warm=airOAT>bypassLimit(airAlt)
    local targets={}
    for j=0,1 do
        local cutoff=inhibit or (special and j==1)
        local apuFeed=apu and open[2*j] and (j==0 or open[1]) and not active[j]
        local singleBleed=airRunning[0]==1 and airRunning[1]==1 and (active[0]~=active[1])
        local sch=schedule(j,cutoff,apuFeed,special,starting,singleBleed)
        A_schedule[j]=sch
        local run,stby,trimFlow,_,trimFail=packState(j,available[j],cutoff,warm,normal[1-j])
        local valve,rate=valveDemand(j,sch,apuFeed,dt)
        if not run then valve,rate=0,0 end
        A_backup_full_open[j]=bit(valve==2 and A_ctc_backup[j]==1 and A_temp_invalid[j]~=0)
        if run and not normal[1-j] and not apuFeed and A_ctc_backup[j]==0 and not special then
            rate=math.min(rate*1.62,394*.81)
        end
        A_apu_demand[j]=apuFeed and rate or 0
        local flow=movePack(j,dt,rate,valve,available[j],cutoff or (stby and not run),ground)
        A_pack_standby[j]=bit(stby)
        A_pack_off_light[j]=light(not flow)
        A_trim_fault_light[j]=light(trimFail)
        B777DR_pack_valves_status[j]=flow and 2 or 0
        B777DR_trim_air_valves_status[j]=2*bit(trimFlow)
        local wing=B777DR_wing_anti_ice_valves_status[j]==2
        B777DR_pack_trim_sw_pos[j*3]=bit(pack[j+1])
        B777DR_pack_trim_sw_pos[j+1]=bit(trim[j+1])
        local pump=airADP[j+1]==1 and A_segment[j+1]==1
        -- The previous full-flow pack weight was six normalized units.
        local demand=6*A_flow_lbm[j]/197+bit(trimFlow)+3*bit(wing)+7*s[j]+4*bit(pump)
        airDemand[j]=demand
        targets[j]=available[j] and math.max(0,60*clamp(supply[j],0,1)-demand) or 0
    end
    airPackL,airPackR=bit(B777DR_pack_valves_status[0]==2),bit(B777DR_pack_valves_status[1]==2)
    if open[0] and open[1] and open[2] and targets[0]>0 and targets[1]>0 then
        local shared=(targets[0]+targets[1])/2
        targets[0],targets[1]=shared,shared
    end
    local function slew(previous,target)
        local value=target+(previous-target)*math.exp(-dt*2)
        return value<.05 and 0 or value
    end
    for j=0,1 do
        B777DR_duct_press[j]=slew(B777DR_duct_press[j],targets[j])
        local pressure=open[j*2] and targets[j] or 0
        if open[1] and open[2-2*j] then pressure=math.max(pressure,targets[1-j]) end
        if pressure==0 and (cart or (apu and (j==0 or open[1]))) then pressure=60-4*bit(airADP[j+1]==1) end
        A_hyd_duct_press[j]=slew(A_hyd_duct_press[j],A_segment[j+1]==1 and pressure or 0)
    end
    temperatures(dt)
    A_ready=1
end

function after_physics()
    if not high or SIM_PERIOD<=0 then return end
    updateDucts(SIM_PERIOD)
    updateCabin(SIM_PERIOD)
end
