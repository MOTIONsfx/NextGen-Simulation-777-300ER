--[[
*****************************************************************************************
* Script Name: Electronic Engine Control (EEC) Logic
* Author Name: nathroxer
* Script Description: this script contains the logic for engine ignition and control
*****************************************************************************************
--]]

dofile("../../../libs/utils.lua")

--*************************************************************************************--
--**                             FIND X-PLANE DATAREFS                               **--
--*************************************************************************************--

simDR_egt_override                              = find_dataref("sim/operation/override/override_itt_egt")

simDR_startup_running                           = find_dataref("sim/operation/prefs/startup_running")
simDR_N2_percent_indicators                     = find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_N2                                        = find_dataref("sim/flightmodel/engine/ENGN_N2_")
simDR_apu_bleed                                 = find_dataref("sim/cockpit2/bleedair/actuators/apu_bleed")
simDR_EPR_percent_indicators                    = find_dataref("sim/flightmodel/engine/ENGN_EPR")
simDR_egt                                       = find_dataref("sim/flightmodel2/engines/EGT_deg_cel")
simDR_bleed_avail_left                          = find_dataref("sim/cockpit2/bleedair/indicators/bleed_available_left")
simDR_bleed_avail_right                         = find_dataref("sim/cockpit2/bleedair/indicators/bleed_available_right")

simDR_ignition                                  = find_dataref("sim/cockpit2/engine/actuators/ignition_key")
simDR_bus_volts                                 = find_dataref("sim/cockpit2/electrical/bus_volts") --ITS WRITABLE :D
simDR_fuel_cutoff                               = find_dataref("sim/cockpit2/engine/actuators/mixture_ratio")
simDR_engine_igniter_on                         = find_dataref("sim/cockpit2/engine/actuators/igniter_on")
simDR_ff                                        = find_dataref("sim/cockpit2/engine/indicators/fuel_flow_kg_sec") -- fuel flow in kg/s
simDR_OAT                                       = find_dataref("sim/cockpit2/temperature/outside_air_temp_degc") --OAT in Celsius
simDR_N1_bug                                    = find_dataref("sim/cockpit2/engine/actuators/N1_target_bug")
simDR_total_tank_fuel_quantity_kg               = find_dataref("sim/flightmodel/weight/m_fuel_total")
simDR_altitude                                  = find_dataref("sim/cockpit2/gauges/indicators/altitude_ft_pilot") --in feet
simDR_sim_time                                  = find_dataref("sim/time/total_running_time_sec")

B777DR_annun_mode                               = find_dataref("Strato/777/cockpit/annunciator/test_mode")
B777DR_eng_flag_test                            = find_dataref("Strato/777/cockpit/fuel/eng_flag")

simDR_engine_igniter_on                         = find_dataref("sim/cockpit2/engine/actuators/igniter_on")
B777DR_fuel_cutoff_switch_pos                   = find_dataref("Strato/777/cockpit/ovhd/fuel/cutoff_switch_position") --0 = L, 1 = R
simDR_fuel_cutoff                              = find_dataref("sim/cockpit2/engine/actuators/mixture_ratio")
B777DR_fuel_flow_indicated                      = deferred_dataref("Strato/777/cockpit/engines/fuel_flow_indicated", "array[2]")

simCMD_igniter_on_1         = find_command("sim/igniters/igniter_contin_on_1")
simCMD_igniter_on_2         = find_command("sim/igniters/igniter_contin_on_2")

simCMD_igniter_off_1        = find_command("sim/igniters/igniter_contin_off_1")
simCMD_igniter_off_2        = find_command("sim/igniters/igniter_contin_off_2")

simCMD_starter_on_1         = find_command("sim/starters/engage_starter_1")
simCMD_starter_on_2         = find_command("sim/starters/engage_starter_2")

simCMD_starter_off_1        = find_command("sim/starters/shut_down_1")
simCMD_starter_off_2        = find_command("sim/starters/shut_down_2")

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

--create datarefs

B777DR_ovhd_eec_button_pos                     = deferred_dataref("Strato/777/cockpit/ovhd/eec/position", "array[3]")
B777DR_ovhd_eec_button_target                  = deferred_dataref("Strato/777/cockpit/ovhd/eec/target", "array[3]")

B777DR_ovhd_ign_switch_pos                     = deferred_dataref("Strato/777/cockpit/ovhd/ignition/position", "array[2]")
B777DR_ovhd_ign_switch_target                  = deferred_dataref("Strato/777/cockpit/ovhd/ignition/target", "array[2]")
B777DR_EEC_status                              = deferred_dataref("Strato/777/cockpit/ovhd/eec/status", "array[2]")

--annunciators

B777DR_annun_autostart_off                     = deferred_dataref("Strato/777/cockpit/annunciator/eec/autostart_off", "number")
B777DR_annun_eec_altn                          = deferred_dataref("Strato/777/cockpit/annunciator/eec/eec_altn", "array[2]")


--*************************************************************************************--



dofile("../../../libs/nextgen.lua")
NG_bind("start")
local function eng(n) return find_dataref("Strato/777/engines/"..n) end
startN1=find_dataref("sim/cockpit2/engine/indicators/N1_percent")
startDuct=find_dataref("Strato/777/air/duct_press")
startValve=find_dataref("Strato/777/air/starter_valve_status")
startSpar=find_dataref("Strato/777/cockpit/fuel/spar_valve_open")
startFire=find_dataref("Strato/777/fuel/fire_handle")
startGround=find_dataref("sim/flightmodel/failures/onground_any")
startFault=eng("start_fault")
n1Red=eng("n1_red")
egtBand=eng("egt_band")
indicatedEGT=find_dataref("sim/cockpit2/engine/indicators/EGT_deg_C")
startPhase=eng("start_phase")
startAttempt=eng("start_attempt")
startIgniters=eng("igniters")
startAutoOff=eng("auto_off")
local starter={simCMD_starter_on_1,simCMD_starter_on_2}
local igniter={simCMD_igniter_on_1,simCMD_igniter_on_2}
local states={}
local function b(v) return v and 1 or 0 end
local function command(c,on,was)
    if on~=was then
        if on then c:start() else c:stop() end
    end
    return on
end
local function resetStart(s)
    s.attempt,s.motor,s.burn,s.purge,s.cool,s.fail,s.final=1,0,0,0,false,false,false
end
local function releaseCommands()
    for i,s in pairs(states) do
        if s.spin then starter[i+1]:stop() end
        if s.spark then igniter[i+1]:stop() end
        startValve[i]=0
    end
end
function aircraft_unload() releaseCommands() end
local function initStart()
    releaseCommands()
    for i=0,1 do
        states[i]={spin=false,spark=false}
        resetStart(states[i])
        B777DR_ovhd_ign_switch_target[i]=1
        B777DR_ovhd_ign_switch_pos[i]=1
        startValve[i],startFault[i],startPhase[i],startAttempt[i],startIgniters[i]=0,0,0,0,0
    end
    B777DR_ovhd_eec_button_target[2],B777DR_ovhd_eec_button_pos[2]=1,1
    startAutoOff=0
end

-- FCOM 7.20 GE start sequence. Percent cut-in, idle, heat, pressure and
-- shaft/light-off timers below are calibrations for the simulated engine.
function B777_ignition()
    local auto=B777DR_ovhd_eec_button_target[2]>.5
    local airborne=startGround==0
    local dt=math.max(0,math.min(.2,SIM_PERIOD))
    startAutoOff=b(not auto)
    for i=0,1 do
        local s=states[i]
        local n2,n1,egt=simDR_N2_percent_indicators[i],startN1[i],simDR_egt[i]
        local run=B777DR_fuel_cutoff_switch_pos[i]>.5 and startFire[i]==0
        local selected=B777DR_ovhd_ign_switch_target[i]<.5
        local idle=n2>=55
        n1Red[i]=b(n1>=109)
        local egtDisplay=indicatedEGT[i]
        local redline=(not idle or not run) and 750 or 1090
        egtBand[i]=egtDisplay>=redline and 2 or egtDisplay>=1050 and 1 or 0
        local air=startDuct[i]>=12
        local ready=n2>=22
        local spar=startSpar[i]==1
        if not run or not auto or airborne or not selected and not s.fail then resetStart(s) end
        if selected and run and auto and not airborne and not s.fail then
            s.motor=s.motor+dt
            if s.cool then
                if n2<30 then s.cool=false end
            elseif s.purge>0 then
                if air then s.purge=math.max(0,s.purge-dt) end
                if s.purge==0 and s.final then s.fail=true end
            elseif s.burn>0 and (egt>=750 or (s.burn>=15 and egt<s.base+15) or (s.burn>=45 and not idle)) then
                s.cool=idle
                s.purge=egt>=750 and 30 or 6
                s.final=s.attempt>=3
                s.attempt=math.min(3,s.attempt+1)
                s.burn=0
            end
            if s.motor>180 or (not idle and not s.cool and
                ((s.motor>10 and not air) or (s.motor>25 and n2<3 and s.purge==0)
                or (s.burn>10 and n1<.2))) then s.fail=true end
        end
        if s.fail or idle and not s.cool and s.purge==0 then
            B777DR_ovhd_ign_switch_target[i]=1
            selected=false
        end
        local purge=s.purge>0
        local key=b(selected)+2*b(run)+4*b(auto)+8*b(idle)+16*b(air)+32*b(purge)
            +64*b(s.fail)+128*b(ready)+256*b(spar)+512*b(airborne)+1024*b(s.cool)
        local out=NG_result(i,key)
        if not out then
            local valve=selected and not idle and not s.fail and not s.cool
            local ok=not s.fail and not purge and not s.cool
            local light=run and ok and not idle and (not auto or ready and (airborne or valve and air))
            out=b(valve)+2*b(valve and air)+4*b(light)+8*b(run and spar and ok and (light or idle))
        end
        local valve,spin,spark,fuel=NG_flag(out,1),NG_flag(out,2),NG_flag(out,4),NG_flag(out,8)
        if spark and fuel then
            if s.burn==0 then s.base=egt end
            s.burn=s.burn+dt
        else s.burn=0 end
        s.spin=command(starter[i+1],spin,s.spin)
        s.spark=command(igniter[i+1],spark,s.spark)
        simDR_fuel_cutoff[i]=fuel and (s.attempt==3 and not idle and .9 or 1) or 0
        startValve[i],B777DR_eng_flag_test[i]=b(valve),b(spin)
        startIgniters[i]=spark and (s.attempt>1 and 2 or 1) or 0
        startFault[i]=b(s.fail or not airborne and not auto and run and not ready)
        startPhase[i]=s.fail and 6 or s.cool and 5 or purge and 4 or idle and run and 3 or spark and 2 or valve and 1 or 0
        startAttempt[i]=(selected or s.fail) and s.attempt or 0
    end
end

-- 777-300ER GE90-115B. FCOM PDF 1126, 1127, 1133 and 1163 (ALTN only).
local goaround={
    {70.0,93.7,93.8,94.1,93.9,93.8,93.7,93.6,93.4,93.3,92.6,91.5,90.5,89.6},
    {60.0,96.5,96.6,96.9,96.7,96.6,96.5,96.4,96.2,96.1,95.4,94.3,93.4,92.5},
    {55.0,97.8,98.0,98.3,98.1,97.9,97.9,97.7,97.6,97.4,96.7,95.7,94.7,93.9},
    {50.0,99.1,99.3,99.6,99.4,99.3,99.2,99.1,98.9,98.7,98.0,97.0,96.1,95.2},
    {45.0,100.2,100.7,101.1,101.0,100.9,100.7,100.5,100.4,100.0,99.3,98.3,97.3,96.5},
    {40.0,101.5,102.4,103.2,103.2,102.8,102.6,102.3,102.0,101.4,100.5,99.5,98.6,97.8},
    {35.0,101.2,103.9,105.8,105.4,105.1,104.7,104.3,103.8,102.7,101.7,100.6,99.7,98.9},
    {30.0,100.4,103.1,105.9,106.8,107.3,106.8,106.6,106.4,105.0,103.4,101.9,100.8,100.0},
    {25.0,99.5,102.2,105.0,105.9,106.5,107.0,107.4,107.4,106.8,105.7,104.0,102.3,101.3},
    {20.0,98.7,101.4,104.1,105.0,105.6,106.1,106.5,107.0,106.8,106.3,105.2,104.2,103.3},
    {15.0,97.9,100.5,103.2,104.1,104.7,105.2,105.6,106.1,105.9,105.5,104.9,104.4,104.0},
    {10.0,97.0,99.6,102.3,103.2,103.8,104.3,104.7,105.1,105.0,104.6,104.0,103.5,103.4},
    {5.0,96.1,98.7,101.4,102.3,102.9,103.4,103.8,104.2,104.1,103.7,103.1,102.6,102.5},
    {0.0,95.3,97.8,100.5,101.4,102.0,102.4,102.8,103.3,103.1,102.7,102.2,101.7,101.6},
    {-10.0,93.5,96.0,98.6,99.5,100.1,100.5,100.9,101.4,101.2,100.8,100.3,99.8,99.7},
    {-20.0,91.7,94.2,96.7,97.6,98.2,98.6,99.0,99.4,99.3,98.9,98.3,97.9,97.8},
    {-30.0,89.9,92.3,94.8,95.6,96.2,96.6,97.0,97.4,97.3,96.9,96.4,95.9,95.8},
    {-40.0,88.0,90.4,92.8,93.6,94.2,94.6,95.0,95.4,95.3,94.9,94.4,93.9,93.9},
    {-50.0,86.1,88.4,90.8,91.6,92.2,92.6,93.0,93.3,93.2,92.9,92.3,91.9,91.8},
}
local climb={
    {60.0,88.3,88.1,90.3,91.0,93.1,96.7,99.6,101.7,101.8,101.3},
    {50.0,90.6,90.4,90.2,89.6,91.7,95.3,98.0,100.1,100.2,99.7},
    {40.0,92.5,92.4,92.4,92.2,90.5,93.8,96.5,98.6,98.7,98.2},
    {30.0,91.6,94.1,94.2,94.0,93.1,94.2,95.2,97.0,97.1,96.6},
    {20.0,90.1,92.5,95.1,95.8,95.9,95.9,96.9,95.9,95.5,95.0},
    {15.0,89.3,91.7,94.3,96.9,96.9,96.9,97.8,96.6,95.8,95.4},
    {10.0,88.6,90.9,93.5,96.1,98.4,98.1,98.8,97.2,96.5,96.0},
    {5.0,87.8,90.1,92.7,95.2,98.1,99.6,100.1,98.1,97.2,96.8},
    {0.0,87.0,89.3,91.8,94.4,97.3,99.9,101.5,99.3,98.1,97.6},
    {-5.0,86.2,88.5,91.0,93.5,96.4,99.0,101.9,100.5,99.5,98.8},
    {-10.0,85.4,87.7,90.1,92.6,95.5,98.1,100.9,101.3,100.5,100.0},
    {-15.0,84.6,86.8,89.3,91.7,94.5,97.1,100.0,101.0,100.9,100.5},
    {-20.0,83.7,86.0,88.4,90.8,93.6,96.2,99.0,100.1,99.9,99.5},
    {-25.0,82.9,85.1,87.5,89.9,92.7,95.2,98.0,99.1,98.9,98.5},
    {-30.0,82.1,84.3,86.7,89.0,91.8,94.3,97.0,98.1,97.9,97.5},
    {-35.0,81.2,83.4,85.8,88.1,90.8,93.3,96.0,97.0,96.9,96.5},
    {-40.0,80.4,82.5,84.9,87.2,89.8,92.3,95.0,96.0,95.9,95.5},
}
local takeoff={
    {55.0,94.3,96.7,97.0,96.7,96.5,96.6,96.4,96.3,96.1,95.5,94.6,94.2},
    {50.0,95.7,98.1,98.6,98.2,97.9,97.9,97.8,97.6,97.4,96.8,95.9,95.6},
    {45.0,97.2,99.6,100.1,99.8,99.4,99.3,99.1,98.9,98.8,98.2,97.3,96.9},
    {40.0,98.9,101.2,101.9,101.4,101.0,100.8,100.6,100.4,100.0,99.4,98.6,98.2},
    {35.0,100.9,102.7,104.7,104.2,103.1,102.6,102.1,101.7,101.1,100.4,99.6,99.3},
    {30.0,100.5,103.7,106.9,106.4,105.6,105.0,104.3,103.7,102.6,101.5,100.7,100.3},
    {25.0,99.7,102.8,106.0,106.7,107.3,107.2,106.7,106.5,105.3,103.8,102.4,101.8},
    {20.0,98.8,101.9,105.1,105.8,106.4,106.8,107.1,107.5,106.8,105.9,104.8,104.3},
    {15.0,98.0,101.1,104.2,104.9,105.5,105.8,106.2,106.5,106.4,106.1,105.6,105.3},
    {10.0,97.1,100.2,103.3,104.0,104.6,104.9,105.3,105.6,105.5,105.2,104.9,104.8},
    {5.0,96.3,99.3,102.4,103.0,103.7,104.0,104.3,104.7,104.5,104.2,104.0,103.8},
    {0.0,95.4,98.4,101.4,102.1,102.7,103.1,103.4,103.7,103.6,103.3,103.0,102.9},
    {-10.0,93.6,96.6,99.6,100.2,100.8,101.2,101.5,101.8,101.7,101.4,101.1,101.0},
    {-20.0,91.8,94.7,97.7,98.3,98.9,99.2,99.5,99.9,99.7,99.5,99.2,99.0},
    {-30.0,90.0,92.8,95.7,96.3,96.9,97.2,97.5,97.9,97.7,97.5,97.2,97.1},
    {-40.0,88.1,90.9,93.7,94.3,94.9,95.2,95.5,95.8,95.7,95.4,95.2,95.0},
    {-50.0,86.2,88.9,91.7,92.3,92.9,93.1,93.4,93.8,93.6,93.4,93.1,93.0},
}
local cruise={
    {780,84.2,85.9,87.1,89.6},
    {740,83.4,84.8,85.9,87.7,90.7},
    {700,82.5,83.7,84.9,86.1,88.3},
    {660,81.0,82.5,83.7,84.9,86.4,89.1},
    {620,79.4,81.1,82.5,83.8,84.9,86.7},
    {580,77.6,79.4,81.1,82.4,83.6,84.8,87.5},
    {540,75.9,77.5,79.3,81.0,82.3,83.4,85.2,88.6},
    {500,74.4,75.7,77.3,79.1,80.7,82.1,83.5,85.9},
    {460,72.8,74.0,75.3,77.0,78.9,80.4,82.1,84.0,86.5},
    {420,70.8,72.3,73.5,74.8,76.5,78.4,80.3,82.4,84.2,86.8},
    {380,68.5,70.1,71.6,72.8,74.2,75.9,78.2,80.4,82.5,84.3},
    {340,65.9,67.6,69.2,70.7,72.0,73.3,75.3,78.0,80.3,82.5},
}
ratingAlt=find_dataref("sim/flightmodel2/position/pressure_altitude")
ratingTAT=find_dataref("sim/cockpit2/temperature/outside_air_LE_temp_degc")
ratingMass=find_dataref("sim/flightmodel/weight/m_total")
ratingPacks=find_dataref("Strato/777/air/pack_valves_status")
ratingBleed=find_dataref("Strato/777/air/bleed_valves_status")
ratingIce=find_dataref("sim/cockpit2/ice/ice_inlet_heat_on_per_engine")
ratingWing=find_dataref("sim/cockpit2/ice/ice_surfce_heat_on")
ratingRa=find_dataref("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
ratingVsi=find_dataref("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
atGA=find_dataref("Strato/777/autothr/go_around")
ratingFlap=find_dataref("sim/cockpit2/controls/flap_handle_request_ratio")
ratingMode=find_dataref("Strato/777/engines/rating_mode")
ratingValid=find_dataref("Strato/777/engines/rating_in_table")
ratingLrc=find_dataref("Strato/777/engines/lrc_n1")
ratingClb=find_dataref("Strato/777/engines/clb_n1")
ratingTO=find_dataref("Strato/777/engines/to_n1")
ratingGA=find_dataref("Strato/777/engines/ga_n1")
ratingReduction=find_dataref("Strato/777/engines/reduction_ft")
local toAlt={-2,-1,0,1,2,3,4,5,6,7,8,8.4}
local gaAlt={-2,-1,0,1,2,3,4,5,6,7,8,9,10}
local clAlt={0,5,10,15,20,25,30,35,40,43}
local crAlt={25,27,29,31,33,35,37,39,41,43}
local function blend(x,a,b,u,v)
    if x==a then return u end
    if x==b then return v end
    if u and v then return u+(v-u)*(x-a)/(b-a) end
end
local function atAlt(x,h,r,offset)
    if x<=h[1] then return r[1+offset] end
    for j=2,#h do
        if x<=h[j] then return blend(x,h[j-1],h[j],r[j-1+offset],r[j+offset]) end
    end
    return r[#h+offset]
end
local function lookup(t,h,x,y)
    if y>=t[1][1] then return atAlt(x,h,t[1],1) end
    for i=2,#t do
        if y>=t[i][1] then
            return blend(y,t[i-1][1],t[i][1],atAlt(x,h,t[i-1],1),atAlt(x,h,t[i],1))
        end
    end
    return atAlt(x,h,t[#t],1)
end
local function inside(t,h,x,y)
    return x>=h[1] and x<=h[#h] and y<=t[1][1] and y>=t[#t][1]
end
clbRequest=find_dataref("Strato/777/controls/clb_request")
local lastClbRequest
local prevGround,approach,departing=true,false,true
local function resetRatings()
    lastClbRequest=clbRequest
    prevGround=startGround==1
    departing,approach=prevGround,false
    ratingReduction=1500
end
function B777_thrust_lim()
    local alt=ratingAlt/1000
    local tat=ratingTAT
    local mass=ratingMass*0.00220462262185
    local packs=(ratingPacks[0]==2 and 1 or 0)+(ratingPacks[1]==2 and 1 or 0)
    local single=(ratingBleed[0]==2)~=(ratingBleed[1]==2)
    local ice=ratingIce[0]==1 or ratingIce[1]==1
    local wing=ratingWing==1
    local function adj(axis)
        local a=atAlt(alt,axis,{.2,.2,.3,.4,.4,.4,.4,.4,.4,.3,.3,.3,.3},0)
        local w=atAlt(alt,axis,{-.2,-.3,-.4,-.5,-.4,-.4,-.4,-.4,-.4,-.4,-.4,-.4,-.4},0)
        return (packs==0 and a or axis==gaAlt and packs==1 and -a or 0)+(wing and w or 0)
    end
    local correction=0
    if wing then
        correction=atAlt(alt,clAlt,single and packs==0 and {-1.1,-.9,-.9,-.6,-.3,-.4,-.5,-.5,-.6,-.6} or {-.6,-.8,-.7,-.5,-.2,-.3,-.3,-.4,-.4,-.4},0)
    elseif ice then correction=atAlt(alt,clAlt,{-.3,-.5,-.4,-.3,-.1,-.2,-.2,-.2,-.2,-.2},0)
    elseif single and packs==2 then correction=atAlt(alt,clAlt,{-.4,-.5,-.4,-.3,-.2,-.3,-.3,-.4,-.4,-.5},0)
    elseif packs==1 then correction=atAlt(alt,clAlt,{-.4,-.5,-.4,-.3,-.2,-.3,-.3,-.4,-.4,-.5},0) end

    -- PI.64.1 covers alternate EEC only. Normal mode retains the model's
    -- full-rated TO estimate with an invalid table flag on THRUST LIM.
    local altTO=lookup(takeoff,toAlt,alt,simDR_OAT)+adj(toAlt)
    local altValid=inside(takeoff,toAlt,alt,simDR_OAT)
    local altL=B777DR_ovhd_eec_button_target[0]>.5
    local altR=B777DR_ovhd_eec_button_target[1]>.5
    ratingTO=(altL or altR) and math.min(altTO,109) or 109
    ratingClb=lookup(climb,clAlt,alt,tat)+correction
    ratingGA=lookup(goaround,gaAlt,alt,tat)+adj(gaAlt)
    ratingLrc=inside(cruise,crAlt,alt,mass) and lookup(cruise,crAlt,alt,mass) or 0
    local g=startGround==1
    if g then
        if not prevGround then approach=true end
        if ratingFlap<.5 then departing,approach=true,false end
    elseif ratingRa>=math.max(400,math.min(9999,ratingReduction)) then
        departing,approach=false,false
    elseif not departing and ratingFlap>=.5 then approach=true end
    if lastClbRequest and lastClbRequest~=clbRequest and not g and atGA~=1 then departing,approach=false,false end
    lastClbRequest=clbRequest
    prevGround=g
    if (not g and atGA==1) or approach then
        ratingMode=4
        ratingValid=b(inside(goaround,gaAlt,alt,tat))
    elseif departing then
        ratingMode=1
        ratingValid=b(altL and altR and altValid)
    else
        ratingMode=ratingLrc>0 and math.abs(ratingVsi)<250 and 3 or 2
        ratingValid=b(inside(climb,clAlt,alt,tat))
    end
    for i=0,1 do
        simDR_N1_bug[i]=ratingMode==1 and (B777DR_ovhd_eec_button_target[i]>.5 and altTO or 109)
            or ratingMode==4 and ratingGA or ratingClb
    end
end

function B777_annunciators()

    if simDR_bus_volts[0] > 18 then

        for i = 0, 1 do

            if B777DR_ovhd_eec_button_pos[i] > 0.95 then
                B777DR_annun_eec_altn[i] = 1
            else
                B777DR_annun_eec_altn[i] = 0
            end

        end

        if B777DR_ovhd_eec_button_pos[2] < 0.05 or B777DR_annun_mode == 1 then
            B777DR_annun_autostart_off = 1
        else
            B777DR_annun_autostart_off = 0
        end

    else
        for i = 0, 1 do
            B777DR_annun_eec_altn[i] = 0
        end

        B777DR_annun_autostart_off = 0
    end

end


function B777_ign_1_up_cmdHandler(phase, duration)
    if phase == 0 or phase == 1 then
        B777DR_ovhd_ign_switch_target[0] = math.min(B777DR_ovhd_ign_switch_target[0]+1, 1)
    end
end

function B777_ign_1_down_cmdHandler(phase, duration)
    if phase == 0 or phase == 1 then
        B777DR_ovhd_ign_switch_target[0] = math.max(B777DR_ovhd_ign_switch_target[0]-1, 0)
        ign_1_flag = true
    else
        ign_1_flag = false
    end
    if phase == 2 then
        if simDR_N2_percent_indicators[0] > 50 and simDR_fuel_cutoff[0] > 0 then
            B777DR_ovhd_ign_switch_target[0] = 1
        end
    end
end

function B777_ign_2_up_cmdHandler(phase, duration)
    if phase == 0 or phase == 1 then
        B777DR_ovhd_ign_switch_target[1] = math.min(B777DR_ovhd_ign_switch_target[1]+1, 1)
    end
end

function B777_ign_2_down_cmdHandler(phase, duration)
    if phase == 0 or phase == 1 then
        B777DR_ovhd_ign_switch_target[1] = math.max(B777DR_ovhd_ign_switch_target[1]-1, 0)
        ign_2_flag = true
    else
        ign_2_flag = false
    end
    if phase == 2 then
        if simDR_N2_percent_indicators[1] > 50 and simDR_fuel_cutoff[1] > 0 then
            B777DR_ovhd_ign_switch_target[1] = 1
        end
    end
end

B777CMD_ign_1_sel_up                              = deferred_command("Strato/777/cockpit/ovhd/ign_1/sel_up", "apu switch up", B777_ign_1_up_cmdHandler)
B777CMD_ign_1_sel_down                            = deferred_command("Strato/777/cockpit/ovhd/ign_1/sel_down", "apu switch down", B777_ign_1_down_cmdHandler)
B777CMD_ign_2_sel_up                              = deferred_command("Strato/777/cockpit/ovhd/ign_2/sel_up", "apu switch up", B777_ign_2_up_cmdHandler)
B777CMD_ign_2_sel_down                            = deferred_command("Strato/777/cockpit/ovhd/ign_2/sel_down", "apu switch down", B777_ign_2_down_cmdHandler)


function aircraft_load()
end

function flight_start()


    ign_1_flag = false
    ign_2_flag = false

    initStart()
    resetRatings()
end

function after_physics()

    for i = 0, 2 do
        B777DR_ovhd_eec_button_pos[i] = utils.animate(B777DR_ovhd_eec_button_target[i], B777DR_ovhd_eec_button_pos[i], 15)
    end

    for i = 0, 1 do
        B777DR_ovhd_ign_switch_pos[i] = utils.animate(B777DR_ovhd_ign_switch_target[i], B777DR_ovhd_ign_switch_pos[i], 15)
    end

    B777_ignition()
    B777_thrust_lim()
    B777_annunciators()


end
