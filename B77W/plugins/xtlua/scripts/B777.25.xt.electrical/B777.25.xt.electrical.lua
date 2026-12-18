--[[
*****************************************************************************************
* Script Name: Electrical System
* Author Name: nathroxer
* Script Description: script for electrical system and gen logic with manipulators
*****************************************************************************************
--]]

dofile("../../../libs/utils.lua")
dofile("../../../libs/nextgen.lua")
NG_bind("elec")

--*************************************************************************************--
--**                             FIND X-PLANE DATAREFS                               **--
--*************************************************************************************--

simDR_time_elapsed                             = find_dataref("sim/time/total_running_time_sec")
simDR_startup_running                           = find_dataref("sim/operation/prefs/startup_running")
simDR_battery                                   = find_dataref("sim/cockpit2/electrical/battery_on")
simDR_gpu_on                                    = find_dataref("sim/cockpit/electrical/gpu_on")
simDR_apu_gen_on                                = find_dataref("sim/cockpit2/electrical/APU_generator_on")
simDR_apu_N1_percent                            = find_dataref("sim/cockpit2/electrical/APU_N1_percent")
simDR_generator_on                              = find_dataref("sim/cockpit2/electrical/generator_on")
simDR_N2_percent_indicators                     = find_dataref("sim/cockpit2/engine/indicators/N2_percent")
simDR_generator_1_failed                        = find_dataref("sim/operation/failures/rel_genera0")
simDR_generator_2_failed                        = find_dataref("sim/operation/failures/rel_genera1")
simDR_apu_failed                                = find_dataref("sim/operation/failures/rel_apu")
simDR_apu_switch_status                         = find_dataref("sim/cockpit/engine/APU_switch")
simDR_gpu_volts                                 = find_dataref("sim/cockpit2/electrical/GPU_generator_volts")
simDR_battery_voltage                           = find_dataref("sim/cockpit2/electrical/battery_voltage_actual_volts")
simDR_battery_amps                              = find_dataref("sim/cockpit2/electrical/battery_amps")




--create datarefs

B777DR_left_main_bus_volts                     = deferred_dataref("Strato/777/cockpit/elec/left_main_bus_volts", "number")
B777DR_left_xfr_bus_volts                      = deferred_dataref("Strato/777/cockpit/elec/left_xfr_bus_volts", "number")
B777DR_right_main_bus_volts                    = deferred_dataref("Strato/777/cockpit/elec/right_main_bus_volts", "number")
B777DR_right_xfr_bus_volts                     = deferred_dataref("Strato/777/cockpit/elec/right_xfr_bus_volts", "number")

B777DR_ovhd_elec_button_pos                     = deferred_dataref("Strato/777/cockpit/ovhd/elec/position", "array[14]")
B777DR_ovhd_elec_button_target                  = deferred_dataref("Strato/777/cockpit/ovhd/elec/target", "array[14]")

B777DR_ovhd_apu_switch_pos                      = deferred_dataref("Strato/777/cockpit/ovhd/elec/apu/position", "number")
B777DR_ovhd_apu_switch_target                   = deferred_dataref("Strato/777/cockpit/ovhd/elec/apu/target", "number")

B777DR_ext_pwr_primary_switch_mode              = deferred_dataref("Strato/777/cockpit/elec/ext_pwr_primary_switch_mode", "number")
B777DR_ext_pwr_secondary_switch_mode            = deferred_dataref("Strato/777/cockpit/elec/ext_pwr_secondary_switch_mode", "number")

B777DR_left_backup_gen_on                     = deferred_dataref("Strato/777/cockpit/elec/left_backup_gen_on", "number")
B777DR_right_backup_gen_on                    = deferred_dataref("Strato/777/cockpit/elec/right_backup_gen_on", "number")

--annunciators


B777DR_annun_pos                                = deferred_dataref("Strato/777/cockpit/annunciator/pos", "number")
B777DR_annun_target                             = deferred_dataref("Strato/777/cockpit/annunciator/target", "number")
B777DR_annun_mode                               = deferred_dataref("Strato/777/cockpit/annunciator/test_mode", "number")

B777DR_annun_elec_battery_off                   = deferred_dataref("Strato/777/cockpit/annunciator/elec/battery_off", "number")
B777DR_annun_elec_ext_pwr_primary_avail         = deferred_dataref("Strato/777/cockpit/annunciator/elec/ext_pwr_primary_avail", "number")
B777DR_annun_elec_ext_pwr_primary_on            = deferred_dataref("Strato/777/cockpit/annunciator/elec/ext_pwr_primary_on", "number")
B777DR_annun_elec_ext_pwr_secondary_avail       = deferred_dataref("Strato/777/cockpit/annunciator/elec/ext_pwr_secondary_avail", "number")
B777DR_annun_elec_ext_pwr_secondary_on          = deferred_dataref("Strato/777/cockpit/annunciator/elec/ext_pwr_secondary_on", "number")
B777DR_annun_elec_apu_gen_off                   = deferred_dataref("Strato/777/cockpit/annunciator/elec/apu_gen_off", "number")
B777DR_annun_elec_apu_failed                    = deferred_dataref("Strato/777/cockpit/annunciator/elec/apu_fail", "number")

B777DR_annun_elec_gen_ctrl_off                  = deferred_dataref("Strato/777/cockpit/annunciator/elec/gen_ctrl_off", "array[2]")
B777DR_annun_elec_gen_drive                     = deferred_dataref("Strato/777/cockpit/annunciator/elec/gen_drive_off", "array[4]")

B777DR_annun_elec_bus_tie_off                   = deferred_dataref("Strato/777/cockpit/annunciator/elec/bus_tie_off", "array[2]")
B777DR_annun_cabin_util_off                     = deferred_dataref("Strato/777/cockpit/annunciator/elec/cabin_util", "array[2]")

B777DR_GPU                                      = deferred_dataref("Strato/777/cockpit/elec/gpu_on", "number")

B777DR_load_shed                                = deferred_dataref("Strato/777/cockpit/elec/load_shed", "number")

B777DR_bus_tie_test                             = deferred_dataref("Strato/777/cockpit/elec/tie_test", "array[2]")
B777DR_left_AC_proximity                        = deferred_dataref("Strato/777/cockpit/elec/left_AC/tie_test", "array[3]")
B777DR_right_AC_proximity                       = deferred_dataref("Strato/777/cockpit/elec/right_AC/tie_test", "array[4]")
B777DR_AC_status                                = deferred_dataref("Strato/777/cockpit/elec/AC_status", "array[5]")
B777DR_primary_ext_pwr_on                       = deferred_dataref("Strato/777/cockpit/elec/primary_ext_pwr_on", "number")
B777DR_secondary_ext_pwr_on                     = deferred_dataref("Strato/777/cockpit/elec/secondary_ext_pwr_on", "number")

B777DR_apu_gen_dir                              = deferred_dataref("Strato/777/cockpit/elec/apu_gen_direction", "number") --1 for right 0 for left
B777DR_sec_ext_pwr_dir                          = deferred_dataref("Strato/777/cockpit/elec/sec_ext_pwr_direction", "number") --1 for right 0 for left

B777DR_bus_tie_left_open                        = deferred_dataref("Strato/777/cockpit/elec/bus_tie_left_open", "number")
B777DR_bus_tie_right_open                       = deferred_dataref("Strato/777/cockpit/elec/bus_tie_right_open", "number")
B777DR_elec_flow_sharing                        = deferred_dataref("Strato/777/cockpit/elec/flow_sharing", "number")

B777DR_left_TBB                                 = deferred_dataref("Strato/777/cockpit/elec/left_TBB", "number")
B777DR_right_TBB                                = deferred_dataref("Strato/777/cockpit/elec/right_TBB", "number")

B777DR_right_util_avail                         = deferred_dataref("Strato/777/cockpit/elec/right_util_avail", "number")
B777DR_left_util_avail                          = deferred_dataref("Strato/777/cockpit/elec/left_util_avail", "number")
B777DR_batt_charging_status                     = deferred_dataref("Strato/777/cockpit/elec/batt_charging_status", "number") -- 0 = not charging, 1 = charging, 2 = charged
B777DR_apu_batt_charging_status                 = deferred_dataref("Strato/777/cockpit/elec/apu_batt_charging_status", "number") -- 0 = not charging, 1 = charging, 2 = charged

-- MISC

B777DR_autoland_status                          = deferred_dataref("Strato/777/cockpit/autoland/status", "number") -- 0 = off, 2 = active
B777DR_batt_amps_indicated                      = deferred_dataref("Strato/777/cockpit/elec/battery_amps_indicated", "array[2]") -- Indicated battery amps


sourceCount=find_dataref("Strato/777/electrical/online_sources")
converter=find_dataref("Strato/777/electrical/backup_converter")
c2Shed=find_dataref("Strato/777/electrical/c2_shed")
elecGround=find_dataref("sim/flightmodel/failures/onground_any")

E_ready=find_dataref("Strato/777/electrical/ready")
E_main_source=find_dataref("Strato/777/electrical/main_source")
E_tie=find_dataref("Strato/777/electrical/tie")
E_idg=find_dataref("Strato/777/electrical/idg")
E_drive=find_dataref("Strato/777/electrical/drive")
E_backup=find_dataref("Strato/777/electrical/backup")
E_available=find_dataref("Strato/777/electrical/available")
E_invalid_bus=find_dataref("Strato/777/electrical/invalid_bus")
E_tie_trip=find_dataref("Strato/777/electrical/tie_trip")
E_drive_low=find_dataref("Strato/777/electrical/drive_low")
E_drive_hot=find_dataref("Strato/777/electrical/drive_hot")
E_bus_fault=find_dataref("Strato/777/electrical/bus_fault")
E_backup_fault=find_dataref("Strato/777/electrical/backup_fault")
E_converter_fault=find_dataref("Strato/777/electrical/converter_fault")
E_external_block=find_dataref("Strato/777/electrical/external_block")
E_apu_gen_fault=find_dataref("Strato/777/electrical/apu_gen_fault")
E_apu_shutdown=find_dataref("Strato/777/electrical/apu_shutdown")
E_transfer_fault=find_dataref("Strato/777/electrical/transfer_fault")
E_tru_fault=find_dataref("Strato/777/electrical/tru_fault")
E_inverter_fault=find_dataref("Strato/777/electrical/inverter_fault")
E_handling_fault=find_dataref("Strato/777/electrical/handling_fault")
E_pmg_fault=find_dataref("Strato/777/electrical/pmg_fault")
E_charger_fault=find_dataref("Strato/777/electrical/charger_fault")
E_battery_fault=find_dataref("Strato/777/electrical/battery_fault")
E_utility=find_dataref("Strato/777/electrical/utility")
E_galley=find_dataref("Strato/777/electrical/galley")
E_ife=find_dataref("Strato/777/electrical/ife")
E_load_extra=find_dataref("Strato/777/electrical/load_extra")
E_load_capacity=find_dataref("Strato/777/electrical/load_capacity")
E_load_level=find_dataref("Strato/777/electrical/load_level")
E_load_percent=find_dataref("Strato/777/electrical/load_percent")
E_service=find_dataref("Strato/777/electrical/service")
E_handling=find_dataref("Strato/777/electrical/handling")
E_tru=find_dataref("Strato/777/electrical/tru")
E_main_dc=find_dataref("Strato/777/electrical/main_dc")
E_instruments=find_dataref("Strato/777/electrical/instruments")
E_battery_bus=find_dataref("Strato/777/electrical/battery_bus")
E_hot_bus=find_dataref("Strato/777/electrical/hot_bus")
E_apu_bus=find_dataref("Strato/777/electrical/apu_bus")
E_standby_ac=find_dataref("Strato/777/electrical/standby_ac")
E_inverter=find_dataref("Strato/777/electrical/inverter")
E_rat_connected=find_dataref("Strato/777/electrical/rat_connected")
E_standby_fault=find_dataref("Strato/777/electrical/standby_fault")
E_flight_dc=find_dataref("Strato/777/electrical/flight_dc")
E_psa_source=find_dataref("Strato/777/electrical/psa_source")
E_autostart=find_dataref("Strato/777/electrical/autostart")
E_battery_volts=find_dataref("Strato/777/electrical/battery_volts")
E_autoland_isolated=find_dataref("Strato/777/electrical/autoland_isolated")
E_rat_kva=find_dataref("Strato/777/electrical/rat_kva")
E_left_pump_shed=find_dataref("Strato/777/electrical/left_pump_shed")
E_battery_standby=find_dataref("Strato/777/electrical/battery_standby")
E_tcas_power=find_dataref("Strato/777/electrical/tcas_power")
E_standby_selector=find_dataref("Strato/777/electrical/standby_selector")
E_standby_test=find_dataref("Strato/777/electrical/standby_test")
E_backup_test=find_dataref("Strato/777/electrical/backup_test")
afdsIsolation=find_dataref("Strato/777/afds/bus_request")
gsMode=find_dataref("sim/cockpit2/autopilot/glideslope_status")
apOn=find_dataref("Strato/777/afds/engaged")
engineStart=find_dataref("Strato/777/air/starter_valve_status")
ratVolts=find_dataref("Strato/777/hydraulics/rat/generator_volts")
ratFault=find_dataref("Strato/777/hydraulics/rat/generator_fail")
hydPrim=find_dataref("Strato/777/hydraulics/pump/primary/state")
hydDemand=find_dataref("Strato/777/hydraulics/pump/demand/actual")

-- FCOM 6.20 and AMM 31-61-00-077. Keep a single solution for the
-- contactors, system consumers, P5 lamps, upper EICAS and ELEC page.
local L,R,APU,PRI,SEC=1,2,3,4,5
local function bit(value) return value and 1 or 0 end
local function ac(value) return value and 115 or 0 end
local function dc(value) return value and 28 or 0 end
local function sw(i) return B777DR_ovhd_elec_button_pos[i]>.5 end
local function running(i) return simDR_N2_percent_indicators[i]>60 end
local function failed(code) return code==6 end
local disconnected,previousIDG,previousAPU,autoAPU,hadAC
local inhibitAuto,hadEngines,testUntil,testSide
local previousTime,bridgeUntil,restoreTime,shed,previousExt
local function resetNetwork()
    disconnected,previousIDG={},{ }
    previousAPU,autoAPU,hadAC=false,false,false
    previousTime,bridgeUntil,restoreTime,shed,previousExt=0,{},{},{},{}
    inhibitAuto,hadEngines,testUntil,testSide=false,nil,0,0
    E_ready=0
    E_apu_shutdown=0
    B777DR_ext_pwr_primary_switch_mode=0
    B777DR_ext_pwr_secondary_switch_mode=0
end
resetNetwork()

-- FCOM 6.20.6-8. A single frequency converter can supply both XFR buses.
-- The converter never energizes a main AC bus.
function B777_transfer(left,right)
    local count=(left and 1 or 0)+(right and right~=left and 1 or 0)
    sourceCount=count
    local l,r=B777DR_left_main_bus_volts,B777DR_right_main_bus_volts
    local useL,useR=l<30,r<30
    if count==1 and not useL and not useR then
        if right=="right_idg" or right=="ext_prim" then useL=true else useR=true end
    end
    local landing=B777DR_autoland_status==2 or afdsIsolation==1 or
        (elecGround==0 and apOn==1 and (gsMode==1 or gsMode==2))
    if E_backup_test==1 then useL=true end
    if E_backup_test==2 then useR=true end
    if landing then useR=true end
    if E_transfer_fault[0]==1 then useL=false end
    if E_transfer_fault[1]==1 then useR=false end
    converter=0
    if (useL or useR) and E_converter_fault~=1 then
        for i=0,1 do
            if running(i) and sw(8+i) and E_backup_fault[i]~=1 then
                converter=i+1
                break
            end
        end
    end
    local bl,br=converter>0 and useL,converter>0 and useR
    B777DR_left_backup_gen_on=bit(converter==1)
    B777DR_right_backup_gen_on=bit(converter==2)
    B777DR_left_TBB=bit(not bl and l>30 and E_transfer_fault[0]~=1)
    B777DR_right_TBB=bit(not br and r>30 and E_transfer_fault[1]~=1)
    B777DR_left_xfr_bus_volts=ac(bl or B777DR_left_TBB==1)
    B777DR_right_xfr_bus_volts=ac(br or B777DR_right_TBB==1)
    E_autoland_isolated=bit(landing and left=="left_idg" and right=="right_idg" and br and not bl)
    local engine=left=="left_idg" or right=="right_idg"
    c2Shed=bit(count==0 or (elecGround==1 and count==1 and not engine))
end

local names={"left_idg","right_idg","apu_gen","ext_prim","ext_sec"}
local function assignAC()
    local idg,tie={},{}
    for i=0,1 do
        if sw(4+2*i) or E_drive_hot[i]==1 then
            disconnected[i]=true
            B777DR_ovhd_elec_button_target[4+2*i]=0
        end
        local engine=running(i)
        local bad=failed(i==0 and simDR_generator_1_failed or simDR_generator_2_failed)
        local drive=engine and not disconnected[i]
        E_drive[i]=engine and (drive and 1 or -1) or 0
        idg[i]=drive and sw(5+2*i) and not bad
        E_idg[i]=bad and engine and sw(5+2*i) and -1 or 0
        E_backup[i]=(E_backup_fault[i]==1 or E_converter_fault==1) and -1 or bit(engine and sw(8+i))
        tie[i]=sw(12+i) and E_tie_trip[i]==0 and E_bus_fault[i]==0
        B777DR_bus_tie_test[i]=bit(tie[i])
    end
    local ground=elecGround==1
    local gen=simDR_apu_N1_percent>=95 and not failed(simDR_apu_failed) and E_apu_shutdown==0
    local apu=gen and sw(3) and E_apu_gen_fault==0
    local gpu=ground and simDR_gpu_volts>100
    local pa,sa=gpu and E_external_block[0]==0,gpu and E_external_block[1]==0
    B777DR_GPU=bit(gpu)
    E_available[0],E_available[1],E_available[2]=bit(apu),bit(pa),bit(sa)
    local pri=pa and B777DR_ext_pwr_primary_switch_mode==1
    local sec=sa and B777DR_ext_pwr_secondary_switch_mode==1
    -- A newly available IDG takes its own side. Subsequent external
    -- selections can replace an IDG on the ground before shutdown.
    if idg[0] and not previousIDG[0] then sec=false end
    if idg[1] and not previousIDG[1] then pri=false end
    if apu and not previousAPU then sec=false end
    local newPri=pri and not previousExt[1]
    local newSec=sec and not previousExt[2]
    local l=idg[0] and L or nil
    local r=idg[1] and R or nil
    if pri then r=PRI end
    if sec and tie[0] then l=SEC end
    if newPri and not apu and not sec and (not sa or not (idg[0] and idg[1])) then l=nil end
    if newSec and not apu and not pri and not (idg[0] and idg[1]) then r=nil end
    if pri and previousExt[1] and E_main_source[0]==PRI and not (idg[0] and not previousIDG[0]) and not sec then l=nil end
    if sec and previousExt[2] and E_main_source[1]==SEC and not (idg[1] and not previousIDG[1]) and not pri then r=nil end
    if not l and tie[0] and apu then l=APU end
    if not r and tie[1] and apu and l~=SEC then r=APU end
    if E_bus_fault[0]==1 then l=nil end
    if E_bus_fault[1]==1 then r=nil end
    if tie[0] and tie[1] then
        if not l then l=r end
        if not r then r=l end
    end
    if not r and tie[1] and sec then r=SEC end
    -- One common tie bus cannot carry two different power sources.
    local shared=l~=nil and l==r
    for i=0,1 do
        local src=l
        if i==1 then src=r end
        local closed=src and (src==APU or src==SEC or shared)
        E_tie[i]=not tie[i] and -1 or bit(closed)
        E_main_source[i]=src or 0
        local connected=src==i+1
        if connected then E_idg[i]=1 end
        simDR_generator_on[i]=bit(connected)
        previousIDG[i]=idg[i]
    end
    previousAPU=apu
    previousExt[1],previousExt[2]=l==PRI or r==PRI,l==SEC or r==SEC
    B777DR_ext_pwr_primary_switch_mode=bit(previousExt[1])
    B777DR_ext_pwr_secondary_switch_mode=bit(previousExt[2])
    B777DR_primary_ext_pwr_on=bit(previousExt[1])
    B777DR_secondary_ext_pwr_on=bit(previousExt[2])
    simDR_gpu_on=bit(previousExt[1] or previousExt[2])
    simDR_apu_gen_on=bit(l==APU or r==APU)
    B777DR_apu_gen_dir=bit(r==APU and l~=APU)
    B777DR_sec_ext_pwr_dir=bit(r==SEC and l~=SEC)
    B777DR_bus_tie_left_open=bit(E_tie[0]~=1)
    B777DR_bus_tie_right_open=bit(E_tie[1]~=1)
    B777DR_elec_flow_sharing=bit(shared)
    for k,source in ipairs({R,L,APU,PRI,SEC}) do B777DR_AC_status[k-1]=bit(l==source or r==source) end
    for k,src in ipairs({L,APU,SEC}) do B777DR_left_AC_proximity[k-1]=bit(l==src) end
    for k,src in ipairs({R,APU,PRI,SEC}) do B777DR_right_AC_proximity[k-1]=bit(r==src) end
    B777DR_left_main_bus_volts,B777DR_right_main_bus_volts=ac(l),ac(r)
    -- FCOM 6.20.8. Exercise a transfer after an engine start on the
    -- ground. One second is a simulation interval. Skip hot reloads.
    local engines=bit(running(0))+bit(running(1))
    if ground and hadEngines and engines>hadEngines then
        testUntil=simDR_time_elapsed+1
        testSide=running(0) and not running(1) and 1 or 2
    end
    hadEngines=engines
    E_backup_test=ground and l and r and simDR_time_elapsed<testUntil and testSide or 0
    B777_transfer(names[l],names[r])
    E_service=ac(r or apu or pa)
    E_handling=ac(ground and (apu or pa) and E_handling_fault==0)
    return gen
end

-- FCOM 6.20.1 and 13.20.2. Sum each *source's* connected sides. Values
-- are normalized simulation loads per source, not aircraft kVA ratings.
local function manageLoads(now)
    local cabin,ife=sw(11),sw(10)
    local extraPumps=hydPrim[1]==1 and hydPrim[2]==1 and hydDemand[0]==1 and hydDemand[3]==1
    local cabinLoad=cabin and 14 or 0
    local utilLoad=cabin and 9 or 0
    local ifeLoad=ife and 6 or 0
    local any=false
    for src=1,5 do
        local sides,base=0,0
        for i=0,1 do
            if E_main_source[i]==src then
                sides=sides+1
                base=base+37+math.max(0,E_load_extra[i])
            end
        end
        -- AMM 29-10-00-022 contrasts 90 kVA ground and 120 kVA airplane
        -- sources. Normalize the latter to 100 load units.
        local nominal=(src==PRI or src==SEC) and 75 or 100
        local capacity=E_load_capacity[src-1]>0 and E_load_capacity[src-1] or nominal
        local raw=base+sides*(cabinLoad+utilLoad+ifeLoad)
        local eligible=sourceCount==1 and elecGround==0 and extraPumps
        local margin=capacity-base
        local need
        -- Saturate outside the possible 0..58 range. Preserve exact
        -- fractional threshold comparisons for custom nonintegral loads.
        if sides==0 then need=0
        elseif margin%1==0 then
            local headroom=math.max(-1,math.min(58,margin))+1
            need=NG_result(src-1,headroom+64*bit(sides==2)+128*bit(cabin)+256*bit(ife)+512*bit(eligible))
        end
        if not need then
            need=0
            if raw>capacity then need=1 end
            if raw-sides*cabinLoad>capacity then need=2 end
            if raw-sides*(cabinLoad+utilLoad)>capacity then need=3 end
            if base>capacity and eligible then need=4 end
        end
        local level=shed[src] or 0
        if sides==0 or need>=level then
            level=need
            restoreTime[src]=now
        elseif now-(restoreTime[src] or now)>=1 then
            -- Stagger reconnection to avoid restoring all loads in one frame.
            level=level-1
            restoreTime[src]=now
        end
        shed[src]=level
        local remaining=raw
        if level>=1 then remaining=remaining-sides*cabinLoad end
        if level>=2 then remaining=remaining-sides*utilLoad end
        if level>=3 then remaining=remaining-sides*ifeLoad end
        if level>=4 then remaining=remaining-10 end
        for i=0,1 do
            if E_main_source[i]==src then
                E_load_level[i]=level
                E_load_percent[i]=100*remaining/capacity
                if level>=4 then c2Shed=1 end
                if level>0 then any=true end
            end
        end
    end
    for i=0,1 do
        local power=E_main_source[i]>0
        if not power then E_load_level[i],E_load_percent[i]=0,0 end
        local level=E_load_level[i]
        E_galley[i]=ac(power and cabin and level<1)
        E_utility[i]=ac(power and cabin and level<2)
        E_ife[i]=ac(power and ife and level<3)
    end
    B777DR_left_util_avail=bit(E_utility[0]>0)
    B777DR_right_util_avail=bit(E_utility[1]>0)
    B777DR_load_shed=bit(any or (sourceCount>0 and c2Shed==1 and hydPrim[1]==1 and hydPrim[2]==1))
end
-- FCOM 6.20.10-15. Only C1 and C2 TRUs can use the RAT. The main AC,
-- transfer and main DC buses must not be back-fed by standby power.
local function distributeDC(now)
    local l,r=B777DR_left_xfr_bus_volts>0,B777DR_right_xfr_bus_volts>0
    local air=elecGround==0
    local landing=E_autoland_isolated==1
    local rat=not l and not r and ratVolts>=110
    -- Ground maintenance selector 0 AUTO, 1 OFF, 2 momentary BAT.
    local batTest=not air and E_standby_selector==2
    local off=not air and E_standby_selector==1
    local bridgePower=air or sw(0) or batTest
    E_standby_test=bit(batTest and (l or r))
    if l or r then hadAC=true elseif not bridgePower then hadAC=false end
    local batt={}
    for i=0,1 do
        local charge=E_service>0 and E_charger_fault[i]==0
        local v=math.max(0,simDR_battery_voltage[i])
        E_battery_volts[i]=E_battery_fault[i]==1 and 0 or v
        batt[i]=charge and 28 or E_battery_volts[i]
        local amps=simDR_battery_amps[i]
        B777DR_batt_amps_indicated[i]=math.abs(amps)<1.6 and 0 or (amps>0 and math.floor(amps) or math.ceil(amps))
    end
    E_hot_bus,E_apu_bus=batt[0],batt[1]
    local buses=NG_result(5,bit(l)+2*bit(r)+4*bit(ratVolts>=110)+8*bit(E_tru_fault[0]~=0)
        +16*bit(E_tru_fault[1]~=0)+32*bit(E_tru_fault[2]~=0)+64*bit(E_tru_fault[3]~=0)+128*bit(landing))
    if buses then
        for i=0,3 do E_tru[i]=dc(NG_flag(buses,2^i)) end
        E_main_dc[0]=dc(NG_flag(buses,16))
        E_main_dc[1]=dc(NG_flag(buses,32))
        E_rat_connected=bit(NG_flag(buses,64))
    else
        E_tru[0]=dc(l and E_tru_fault[0]==0)
        E_tru[1]=dc((l or rat) and E_tru_fault[1]==0)
        E_tru[2]=dc((r or rat) and E_tru_fault[2]==0)
        E_tru[3]=dc(r and E_tru_fault[3]==0)
        E_main_dc[0]=dc(E_tru[0]>0 or (E_tru[3]>0 and not landing))
        E_main_dc[1]=dc(E_tru[3]>0 or (E_tru[0]>0 and not landing))
        E_rat_connected=bit(rat and (E_tru[1]>0 or E_tru[2]>0))
    end
    local left,right=E_tru[0]>0,E_tru[3]>0
    local c1,c2=E_tru[1]>0,E_tru[2]>0
    -- Approximate standby load, bounded by the 7.5 kVA governor-generator rating.
    E_rat_kva=E_rat_connected==1 and math.min(7.5,2.5*(bit(c1)+bit(c2))) or 0
    local charger=E_service>0 and E_charger_fault[0]==0
    local battery=bridgePower and E_hot_bus>18
    local permitted=air or hadAC or batTest
    local standby=NG_result(6,bit(c1)+2*bit(c2)+4*bit(battery)+8*bit(permitted)
        +16*bit(landing)+32*bit(charger)+64*bit(l)+128*bit(off)+256*bit(E_inverter_fault~=0))
    if standby then
        E_instruments[0]=dc(NG_flag(standby,1))
        E_instruments[1]=dc(NG_flag(standby,2))
        E_battery_standby=bit(NG_flag(standby,4))
        E_battery_bus=NG_flag(standby,8) and 28 or (battery and E_hot_bus or 0)
        E_inverter=bit(NG_flag(standby,16))
        E_standby_ac=ac(NG_flag(standby,32))
    else
        local fromBattery=not c1 and not c2 and battery and permitted
        E_battery_standby=bit(fromBattery)
        E_instruments[0]=dc(c1 or (not landing and c2) or fromBattery)
        E_instruments[1]=dc(c2 or (not landing and c1))
        E_battery_bus=landing and charger and 28 or (c1 or (c2 and not landing)) and 28 or (battery and E_hot_bus or 0)
        E_inverter=bit(not off and (not l or landing) and E_battery_bus>18 and E_inverter_fault==0)
        E_standby_ac=ac(not off and ((l and not landing) or E_inverter==1))
    end
    E_tcas_power=bit(sourceCount>0 and (left or right))
    E_left_pump_shed=bit(elecGround==1 and sourceCount==1 and
        (E_main_source[0]>=PRI or E_main_source[1]>=PRI) and
        (engineStart[0]==1 or engineStart[1]==1))
    if E_left_pump_shed==1 then B777DR_load_shed=1 end
    E_standby_fault=bit(E_inverter_fault==1 or ratFault==1 or
        (not l and not r and air and (E_standby_ac==0 or E_instruments[0]==0)))
    local pmgL=running(0) and E_pmg_fault[0]==0
    local pmgR=running(1) and E_pmg_fault[1]==0
    for i=0,2 do
        local pmg=(i~=2 and pmgL) or (i~=0 and pmgR)
        local secondary=(i==0 and E_main_dc[0]>0) or (i==1 and E_instruments[0]>0) or (i==2 and E_main_dc[1]>0)
        local hot=(i~=2 and E_hot_bus>18 and bridgePower)
        local src=pmg and 1 or secondary and 2 or hot and 3 or 0
        if src>0 then bridgeUntil[i]=now+0.5
        elseif now<(bridgeUntil[i] or 0) then src=4 end
        E_psa_source[i]=src
        E_flight_dc[i]=dc(src>0)
    end
    B777DR_batt_charging_status=bit(B777DR_batt_amps_indicated[0]>0)
    B777DR_apu_batt_charging_status=bit(B777DR_batt_amps_indicated[1]>0)
    -- In-flight loss of both transfer buses overrides the APU selector.
    if l or r or not air then inhibitAuto=false end
    if not air then autoAPU=false
    elseif not l and not r and not inhibitAuto then autoAPU=true end
    E_autostart=bit(autoAPU)
    -- FCOM 7.10.31, 7.30.2. Keep the failed start visible even after
    -- stopping the starter. OFF resets it after an automatic start override.
    if not autoAPU and B777DR_ovhd_apu_switch_pos<.05 then
        E_apu_shutdown=0
    elseif failed(simDR_apu_failed) and (autoAPU or B777DR_ovhd_apu_switch_pos>1.95
        or simDR_apu_switch_status>0 or simDR_apu_N1_percent>=95) then
        E_apu_shutdown=1
    end
    if E_apu_shutdown==1 then
        simDR_apu_switch_status=0
    elseif autoAPU or B777DR_ovhd_apu_switch_pos>1.95 then
        if simDR_apu_N1_percent>=95 then simDR_apu_switch_status=1
        elseif E_apu_bus>18 then simDR_apu_switch_status=2
        else simDR_apu_switch_status=0 end
    elseif B777DR_ovhd_apu_switch_pos<.05 then
        simDR_apu_switch_status=0
    elseif simDR_apu_N1_percent>=95 then simDR_apu_switch_status=1 end
    simDR_battery[1]=bit(simDR_apu_switch_status>0)
end

local function lamps(apuRunning)
    local powered=E_battery_bus>18 or E_instruments[0]>0 or E_service>0
    local test=powered and B777DR_annun_pos<.05
    B777DR_annun_mode=bit(test)
    local function lamp(on) return bit(test or (powered and on)) end
    B777DR_annun_elec_battery_off=lamp(not sw(0))
    B777DR_annun_elec_apu_gen_off=lamp(apuRunning and (not sw(3) or E_apu_gen_fault==1))
    B777DR_annun_elec_apu_failed=lamp(E_apu_shutdown==1 or
        (simDR_apu_switch_status==2 and simDR_apu_N1_percent>0 and simDR_apu_N1_percent<7))
    B777DR_annun_elec_ext_pwr_primary_avail=bit(test or (E_available[1]==1 and B777DR_primary_ext_pwr_on==0))
    B777DR_annun_elec_ext_pwr_secondary_avail=bit(test or (E_available[2]==1 and B777DR_secondary_ext_pwr_on==0))
    B777DR_annun_elec_ext_pwr_primary_on=lamp(B777DR_primary_ext_pwr_on==1)
    B777DR_annun_elec_ext_pwr_secondary_on=lamp(B777DR_secondary_ext_pwr_on==1)
    for i=0,1 do
        B777DR_annun_cabin_util_off[i]=lamp(not sw(10+i))
        B777DR_annun_elec_bus_tie_off[i]=lamp(E_tie[i]==-1)
        B777DR_annun_elec_gen_ctrl_off[i]=lamp(E_idg[i]~=1)
        B777DR_annun_elec_gen_drive[i]=lamp(E_drive_low[i]==1 or E_drive[i]~=1)
        B777DR_annun_elec_gen_drive[i+2]=lamp(not sw(8+i) or E_backup[i]==-1)
    end
end

local function external(key,phase)
    B777DR_ovhd_elec_button_target[key]=bit(phase~=2)
    if phase~=0 or elecGround~=1 then return end
    if key==2 and E_available[1]==1 and (sw(0) or sourceCount>0) then
        B777DR_ext_pwr_primary_switch_mode=1-B777DR_ext_pwr_primary_switch_mode
    elseif key==1 and E_available[2]==1 and (sw(0) or sourceCount>0 or E_available[1]==1) then
        B777DR_ext_pwr_secondary_switch_mode=1-B777DR_ext_pwr_secondary_switch_mode
    end
end
function B777_ext_pwr_primary_cmdHandler(phase) external(2,phase) end
function B777_ext_pwr_secondary_cmdHandler(phase) external(1,phase) end

function B777_apu_up_cmdHandler(phase, duration)
    if phase == 0 then
        B777DR_ovhd_apu_switch_target = math.min(B777DR_ovhd_apu_switch_target+1, 2)
    end
    if phase == 2 then
        if B777DR_ovhd_apu_switch_target == 2 then
            B777DR_ovhd_apu_switch_target = 1
        end
    end
end

function B777_apu_down_cmdHandler(phase, duration)
    if phase == 0 then
        B777DR_ovhd_apu_switch_target = math.max(B777DR_ovhd_apu_switch_target-1, 0)
        if B777DR_ovhd_apu_switch_target == 0 then
            if autoAPU then inhibitAuto=true end
            autoAPU=false
        end
    end
end

function B777_annun_up_cmdHandler(phase, duration)
    if phase == 0 then
        B777DR_annun_target = math.max(B777DR_annun_target - 1, 0)
    end
end

function B777_annun_down_cmdHandler(phase, duration)
    if phase == 0 then
        B777DR_annun_target = math.min(B777DR_annun_target + 1, 2)
    end
end

--init COMMANDS
B777CMD_ext_pwr_primary                         = deferred_command("Strato/777/cockpit/ovhd/elec/ext_pwr_primary", "external power primary", B777_ext_pwr_primary_cmdHandler)
B777CMD_ext_pwr_secondary                       = deferred_command("Strato/777/cockpit/ovhd/elec/ext_pwr_secondary", "external power secondary", B777_ext_pwr_secondary_cmdHandler)
B777CMD_apu_sel_up                              = deferred_command("Strato/777/cockpit/ovhd/apu/sel_up", "apu switch up", B777_apu_up_cmdHandler)
B777CMD_apu_sel_down                            = deferred_command("Strato/777/cockpit/ovhd/apu/sel_down", "apu switch down", B777_apu_down_cmdHandler)

B777CMD_annun_sel_up                            = deferred_command("Strato/777/cockpit/ovhd/annun/sel_up", "annunciator switch up", B777_annun_up_cmdHandler)
B777CMD_annun_sel_down                          = deferred_command("Strato/777/cockpit/ovhd/annun/sel_down", "annunciator down", B777_annun_down_cmdHandler)

function flight_start()
    resetNetwork()
    local running=simDR_startup_running==1
    for i=0,13 do
        local value=bit(running and i~=1 and i~=2 and i~=4 and i~=6)
        B777DR_ovhd_elec_button_target[i]=value
        B777DR_ovhd_elec_button_pos[i]=value
    end
    B777DR_annun_pos,B777DR_annun_target=1,1
    B777DR_annun_mode=0
    B777DR_load_shed=0
    B777DR_autoland_status=0
end

function after_physics()
    local now=simDR_time_elapsed
    if now<previousTime then bridgeUntil,restoreTime,shed={},{},{} end
    previousTime=now
    local speed=math.min(15,1/math.max(0.001,SIM_PERIOD))
    for i=0,13 do
        B777DR_ovhd_elec_button_pos[i]=utils.animate(B777DR_ovhd_elec_button_target[i],B777DR_ovhd_elec_button_pos[i],speed)
    end
    B777DR_ovhd_apu_switch_pos=utils.animate(B777DR_ovhd_apu_switch_target,B777DR_ovhd_apu_switch_pos,speed)
    B777DR_annun_pos=utils.animate(B777DR_annun_target,B777DR_annun_pos,speed)
    simDR_battery[0]=bit(sw(0) or elecGround==0)
    local apuRunning=assignAC()
    manageLoads(now)
    distributeDC(now)
    lamps(apuRunning)
    E_ready=1
end
