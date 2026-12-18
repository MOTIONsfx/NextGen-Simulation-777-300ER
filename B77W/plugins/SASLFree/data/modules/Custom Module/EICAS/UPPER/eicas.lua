--[[
*****************************************************************************************
* Script Name: eicas
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for upper eicas
*****************************************************************************************
--]]

addSearchPath(moduleDirectory .. "/Custom Module/")

include("misc_tools.lua")
include("constants.lua")

--Finding sim datarefs

--Cockpit controls
park_brake_valve = globalPropertyi("Strato/777/gear/park_brake_valve")
throttle_pos = globalPropertyf("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio_all")
throttle_L = globalPropertyfae("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio", 1)
throttle_R = globalPropertyfae("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio", 2)
spoiler_handle = globalPropertyf("Strato/777/cockpit/switches/sb_handle")
stab_trim = globalPropertyf("sim/cockpit2/controls/elevator_trim")
local afDegrade=globalPropertyf("Strato/777/afds/caution")
local afUnavailable=globalPropertyf("Strato/777/afds/no_land")
local afNoTriple=globalPropertyf("Strato/777/afds/land/no_three")
local afPrior,afTriplePrior=0,0
ap_disc_bar = globalPropertyi("Strato/777/mcp/ap_disc_bar")
--Electrical
battery_pos = globalPropertyiae("Strato/777/cockpit/ovhd/elec/position", 1)
battery = globalPropertyi("sim/cockpit/electrical/battery_on")
left_main_bus_volts = globalPropertyf("Strato/777/cockpit/elec/left_main_bus_volts")
left_xfr_bus_volts = globalPropertyf("Strato/777/cockpit/elec/left_xfr_bus_volts")
right_main_bus_volts = globalPropertyf("Strato/777/cockpit/elec/right_main_bus_volts")
right_xfr_bus_volts = globalPropertyf("Strato/777/cockpit/elec/right_xfr_bus_volts")
bus_volts           = globalPropertyfae("sim/cockpit2/electrical/bus_volts", 1)
apu_gen_off = globalPropertyi("Strato/777/cockpit/annunciator/elec/apu_gen_off")
battery_amps = globalPropertyiae("Strato/777/cockpit/elec/battery_amps_indicated", 1)
left_bus_tie = globalPropertyiae("Strato/777/cockpit/ovhd/elec/position", 13)
right_bus_tie = globalPropertyiae("Strato/777/cockpit/ovhd/elec/position", 14)
pass_seats = globalPropertyiae("Strato/777/cockpit/ovhd/elec/position", 11)
cabin_util = globalPropertyiae("Strato/777/cockpit/ovhd/elec/position", 12)
gen_1 = globalPropertyiae("sim/cockpit2/electrical/generator_on", 1)
gen_2 = globalPropertyiae("sim/cockpit2/electrical/generator_on", 2)
--Engines
engine_1_n2 = globalPropertyfae("sim/flightmodel/engine/ENGN_N2_", 1)
engine_2_n2 = globalPropertyfae("sim/flightmodel/engine/ENGN_N2_", 2)
--Fuel
fuel_pump_left_fwd_powered = globalPropertyiae("Strato/777/cockpit/fuel/pump/powered", 1)
fuel_pump_left_aft_powered = globalPropertyiae("Strato/777/cockpit/fuel/pump/powered", 2)
fuel_pump_ctr_left_powered = globalPropertyiae("Strato/777/cockpit/fuel/pump/powered", 3)
fuel_pump_ctr_right_powered = globalPropertyiae("Strato/777/cockpit/fuel/pump/powered", 4)
fuel_pump_right_aft_powered = globalPropertyiae("Strato/777/cockpit/fuel/pump/powered", 5)
fuel_pump_right_fwd_powered = globalPropertyiae("Strato/777/cockpit/fuel/pump/powered", 6)
before_mix_left = globalPropertyiae("sim/flightmodel2/engines/has_fuel_flow_before_mixture", 1)
before_mix_right = globalPropertyiae("sim/flightmodel2/engines/has_fuel_flow_before_mixture", 2)

left_ctr_pump = globalPropertyiae("Strato/777/cockpit/fuel/pump/avail", 2) --Left center pump
right_ctr_pump = globalPropertyiae("Strato/777/cockpit/fuel/pump/avail", 3) --Right center pump

left_fuel_quantity = globalPropertyfae("sim/cockpit2/fuel/fuel_quantity", 1) --Left tank
center_fuel_quantity = globalPropertyfae("sim/cockpit2/fuel/fuel_quantity", 2) --Center tank
right_fuel_quantity = globalPropertyfae("sim/cockpit2/fuel/fuel_quantity", 3) --Right tank
--Indicators
ra_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
ra_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_copilot")
cas_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
cas_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_copilot")
--Hydraulics
pressure_L = globalPropertyiae("Strato/777/hydraulics/press", 1)
pressure_C = globalPropertyiae("Strato/777/hydraulics/press", 2)
pressure_R = globalPropertyiae("Strato/777/hydraulics/press", 3)
--Flight controls
flaps = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 1)
flap_handle = globalPropertyf("sim/cockpit2/controls/flap_ratio")
inbd_flap_L = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 1)
inbd_flap_R = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 2)
--Gear positions
nw_actual = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", 1)
mlg_actual_R = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", 2)
mlg_actual_L = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", 3)
--Operation
on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")

--Finding own datarefs

efis_ctrl = globalProperty("Strato/777/cdu_efis_ctl")
dsp_ctrl = globalProperty("Strato/777/cdu_eicas_ctl")
--eicas_power_upper = globalPropertyi("Strato/777/elec/eicas_power_upper")
park_brake_valve = globalPropertyi("Strato/777/gear/park_brake_valve")
--Flight controls
fbw_mode = globalPropertyi("Strato/777/fctl/pfc/mode")
tac_fail = globalPropertyi("Strato/777/fctl/ace/tac_fail")
fbw_self_test = globalPropertyi("Strato/777/fctl/pfc/selftest")
max_allowable = globalPropertyi("Strato/777/fctl/vmax")
stall_speed = globalPropertyi("Strato/777/fctl/vstall")
manuever_speed = globalPropertyi("Strato/777/fctl/vmanuever")
--Flaps&slats:
flap_load_relief = globalPropertyi("Strato/777/flaps/load_relief")
c_time = globalPropertyf("Strato/777/time/current")
flap_mode = globalPropertyi("Strato/777/flaps/mode")
slat_mode = globalPropertyi("Strato/777/slats/mode")
slat_1 = globalPropertyf("sim/flightmodel2/controls/slat1_deploy_ratio")
slat_2 = globalPropertyf("sim/flightmodel2/controls/slat2_deploy_ratio")
slat_tgt = globalPropertyf("Strato/777/flaps/slat_tgt")
--Gear&brakes
eicas_brake_temp = globalPropertyi("Strato/777/eicas/brake_temp")
eicas_tire_press = globalPropertyi("Strato/777/eicas/tire_press")
altn_gear = globalPropertyi("Strato/777/gear/altn_extnsn")
main_s_locked = globalPropertyi("Strato/777/gear/main_s_locked")
handle_pos = globalPropertyf("Strato/777/gear/norm_extnsn")
acc = globalPropertyi("Strato/777/gear/brake_acc_in_use")
autobrk_mode = globalPropertyi("Strato/777/gear/autobrake_mode")
--Hydraulics
sys_C_press = globalPropertyiae("Strato/777/hydraulics/press", 2)
sys_R_press = globalPropertyiae("Strato/777/hydraulics/press", 3)
stab_cutout_C = globalPropertyi("Strato/777/fctl/stab_cutout_C")
stab_cutout_R = globalPropertyi("Strato/777/fctl/stab_cutout_R")
--Flight controls
ace_spoiler_fail_17 = globalPropertyi("Strato/777/fctl/ace/ace_spoiler_fail_17", 0)
ace_spoiler_fail_2 = globalPropertyi("Strato/777/fctl/ace/ace_spoiler_fail_2", 0)
ace_spoiler_fail_36 = globalPropertyi("Strato/777/fctl/ace/ace_spoiler_fail_36", 0)
ace_spoiler_fail_4 = globalPropertyi("Strato/777/fctl/ace/ace_spoiler_fail_4", 0)
ace_spoiler_fail_5 = globalPropertyi("Strato/777/fctl/ace/ace_spoiler_fail_5", 0)
ace_elevator_fail_L = globalPropertyi("Strato/777/fctl/ace/elevator_fail_L", 0)
ace_elevator_fail_R = globalPropertyi("Strato/777/fctl/ace/elevator_fail_R", 0)
spoiler_fail = {ace_spoiler_fail_17, ace_spoiler_fail_2, ace_spoiler_fail_36, ace_spoiler_fail_4, ace_spoiler_fail_5}
--Cabin stuff:
pass_sgn = globalPropertyi("Strato/777/overhead/pass_sgn")
no_smok = globalPropertyi("Strato/777/overhead/no_smok")
--Doors:
--Passenger:
pax_drs_l_anim = globalProperty("Strato/777/doors/cabin_ent_L_anim")
pax_drs_r_anim = globalProperty("Strato/777/doors/cabin_ent_R_anim")
pax_drs_arm_l = globalProperty("Strato/777/doors/cabin_ent_L_arm")
pax_drs_arm_r = globalProperty("Strato/777/doors/cabin_ent_R_arm")
--Cargo:
cargo_drs_anim = globalProperty("Strato/777/doors/cargo_anim")
--Lights:
lt_caut_cap = globalPropertyi("Strato/777/cockpit/lights/caut_cap")
lt_warn_cap = globalPropertyi("Strato/777/cockpit/lights/warn_cap")
lt_caut_fo = globalPropertyi("Strato/777/cockpit/lights/caut_fo")
lt_warn_fo = globalPropertyi("Strato/777/cockpit/lights/warn_fo")
--Autpoilot
ap_disc = globalPropertyi("Strato/777/autopilot/disc")
alt_alert = globalPropertyi("Strato/777/autopilot/alt_alert")
--Autothrottle
autothr_arm_l = globalPropertyi("Strato/777/mcp/autothr_arm_l")
autothr_arm_r = globalPropertyi("Strato/777/mcp/autothr_arm_r")
--Faults and misc
devmode = globalPropertyi("Strato/777/goku_area/devmode")

--Creating datarefs

recall = createGlobalPropertyi("Strato/777/eicas/rcl", 0)
recall_past = createGlobalPropertyi("Strato/777/eicas/rcl_past", 0)
canc = createGlobalPropertyi("Strato/777/eicas/canc", 0)
windows = createGlobalPropertyfa("Strato/777/windows", {0, 0})
window_target = createGlobalPropertyia("Strato/777/windows_tgt", {0, 0})

font = loadFont("BoeingFont.ttf")

tmp = 0
tmp1 = 0

THS_greenband_min_val = 2.5
THS_greenband_max_val = 9
stab_c_past = 0
stab_time_no_pwr = 0
flaps_past = 0
park_brake_past = 0
handle_past = 1
altn_gear_past = 0
n_conf_warns_past = 0
conf_warns_past = {}
advisories_past = {}
conf_time = 0
advisories_start = 1
flap_retract_time = -11
park_brake_time = -1
park_brake_time_set = false
gear_display_time = -11
gear_transit_time = -26
gear_dn = true
n_adv_last = 0

FLP_FR_THCK = 3
FLP_TXT_LIST = {"F", "L", "A", "P", "S"}
FLP_AD_THCK = 2

flap_nml_rat = {0, 1/8, 1/5, 2/5, 3/5, 4/5, 1}
adv_main = { "PRI FLIGHT COMPUTERS", "HYD PRESS SYS L", "HYD PRESS SYS C", "HYD PRESS SYS R",
	"FLIGHT CONTROLS", "FLAP/SLAT CONTROL"} -- Advisories after which to shift to the right

function IsShutDown() 
	if get(on_ground) == 1 and get(engine_1_n2) < HYD_EDP_MIN_N2 and get(engine_2_n2) < HYD_EDP_MIN_N2 then
		return 1
	end
	return 0
end

function UpdateAdvisorySide(messages, text_L, text_R, text_both, dref_l, dref_r)
	if round(get(dref_l)) == 1 and round(get(dref_r)) == 0 then
		table.insert(messages, tlen(messages) + 1, text_L)
	elseif round(get(dref_l)) == 0 and round(get(dref_r)) == 1 then
		table.insert(messages, tlen(messages) + 1, text_R)
	elseif round(get(dref_l)) == 1 and round(get(dref_r)) == 1 then
		table.insert(messages, tlen(messages) + 1, text_both)
	end
end

function UpdateWindows()
	for i=1,2 do
		local act = globalPropertyfae("Strato/777/windows", i)
		local tgt = globalPropertyiae("Strato/777/windows_tgt", i)
		if get(act) ~= get(tgt) and (get(on_ground) == 1 or get(act) == 0) then
			if math.abs(get(act) - get(tgt)) < 0.05 then
				set(act, get(tgt))
			else
				set(act, get(act) + (get(tgt) - get(act)) * 0.02)
			end
		end
	end
end

local switchStatus=globalPropertyfa("Strato/777/controls/panel_status")
local lastCancel=0
function UpdateCanc(n_adv, n_warn)
    local serial=get(switchStatus,15)
    if type(serial)=="number" and serial~=lastCancel then
        lastCancel=serial
        if n_adv>0 then set(canc,1);advisories_start=1 end
    end
    -- --Updating cancel/recall
	if get(recall) ~= get(recall_past) then
		if get(recall) == 0 and get(c_time) >= tmp + 1 then
			if get(canc) == 1 then
				set(canc, 0)
			else
				local adv_disp = 11 - n_warn
				if n_adv + n_warn > 11 and n_adv - advisories_start >= adv_disp then
					advisories_start = advisories_start + adv_disp
				else
					set(canc, 1)
					advisories_start = 1
				end
			end
			set(recall_past, get(recall))
		elseif get(recall) == 1 then
			set(recall_past, get(recall))
		end
	end
	if get(c_time) >= tmp + 1 then
		tmp = get(c_time)
	end
end


-- FCOM 6.30.1-2. The cautions depend on the bus, and the advisories
-- depend on the breaker, generator or drive, independently of lamp test.
local powerRoot="Strato/777/electrical/"
local function event(name) return globalPropertyf(powerRoot..name) end
local function signals(name) return globalPropertyfa(powerRoot..name) end
local solved=event("ready")
local genState,driveState,lowOil=signals("idg"),signals("drive"),signals("drive_low")
local tieState,backupState=signals("tie"),signals("backup")
local converterFault,standbyFault=event("converter_fault"),event("standby_fault")
local groundRelay=event("handling_fault")
local onBattery=event("battery_standby")
local hotBus=event("hot_bus")
local apuShutdown=event("apu_shutdown")
local apuFault=event("apu_gen_fault")
local apuSpeed=globalPropertyf("sim/cockpit2/electrical/APU_N1_percent")
local p5=globalPropertyfa("Strato/777/cockpit/ovhd/elec/position")
local batteryCurrent=globalPropertyfa("Strato/777/cockpit/elec/battery_amps_indicated")
function UpdateElec(messages)
    if get(solved)~=1 then return end
    local function alert(condition,text)
        if condition then table.insert(messages,text) end
    end
    alert(get(left_main_bus_volts)<30,"ELEC AC BUS L")
    alert(get(right_main_bus_volts)<30,"ELEC AC BUS R")
    alert(get(p5,1)<.5,"ELEC BATTERY OFF")
    alert(get(onBattery)==1 or get(batteryCurrent,1)<0 or get(hotBus)<18,"MAIN BATTERY DISCH")
    alert(get(converterFault)==1,"ELEC BACKUP SYS")
    alert(get(standbyFault)==1,"ELEC STANDBY SYS")
    alert(get(groundRelay)==1 and get(on_ground)==1,"ELEC GND HDLG BUS")
    for i,side in ipairs({"L","R"}) do
        local engine=get(i==1 and engine_1_n2 or engine_2_n2)>60
        alert(get(tieState,i)<0,"ELEC BUS ISLN "..side)
        alert(get(backupState,i)<0 and get(converterFault)==0,"ELEC BACKUP GEN "..side)
        alert(get(lowOil,i)==1 or (engine and get(driveState,i)<0),"ELEC GEN DRIVE "..side)
        alert(get(genState,i)~=1 and (engine or get(on_ground)==0),"ELEC GEN OFF "..side)
    end
    alert(get(apuShutdown)==1,"APU SHUTDOWN")
    alert(get(apuShutdown)==0 and get(apuSpeed)>=95 and (get(p5,4)<.5 or get(apuFault)==1),"ELEC GEN OFF APU")
    alert(get(p5,12)<.5,"ELEC CABIN/UTIL OFF")
    alert(get(p5,11)<.5,"ELEC IFE/SEATS OFF")
end

local pfcsCenter=globalPropertyi("Strato/777/hydraulics/flight_control_pressure")
function UpdatePress(messages) --Update pressure advisories
	eicas_nest = 0
	if get(pressure_L) < 1200 and get(pressure_C) < 1200 and get(pressure_R) < 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS L+C+R")
		if get(pfcsCenter)<1200 then table.insert(messages, "FLIGHT CONTROLS") end
		eicas_nest = 1
	elseif get(pressure_L) >= 1200 and get(pressure_C) < 1200 and get(pressure_R) < 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS R+C")
		if get(pfcsCenter)<1200 then table.insert(messages, "FLIGHT CONTROLS") end
		eicas_nest = 1
	elseif get(pressure_L) < 1200 and get(pressure_C) >= 1200 and get(pressure_R) < 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS L+R")
		if get(pfcsCenter)<1200 then table.insert(messages, "FLIGHT CONTROLS") end
		eicas_nest = 1
	elseif get(pressure_L) < 1200 and get(pressure_C) < 1200 and get(pressure_R) >= 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS L+C")
		if get(pfcsCenter)<1200 then table.insert(messages, "FLIGHT CONTROLS") end
		eicas_nest = 1
	elseif get(pressure_L) < 1200 and get(pressure_C) >= 1200 and get(pressure_R) >= 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS L")
	elseif get(pressure_L) >= 1200 and get(pressure_C) < 1200 and get(pressure_R) >= 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS C")
	elseif get(pressure_L) >= 1200 and get(pressure_C) >= 1200 and get(pressure_R) < 1200 then
		table.insert(messages, tlen(messages) + 1, "HYD PRESS SYS R")
	end
end

-- FCOM 12.30.1-3. Keep sensor faults independent of annunciator test.
local pumpSelection=globalPropertyfa("Strato/777/cockpit/ovhd/fuel/position")
local fuelCaution={["FUEL AUTO JETTISON"]=true,["FUEL JETTISON SYS"]=true,
    ["FUEL PRESS ENG L"]=true,["FUEL PRESS ENG R"]=true,["FUEL QTY LOW"]=true}
local fuelSolved=globalPropertyf("Strato/777/fuel/ready")
local fuelData={}
for _,name in ipairs({"quantity","invalid_qty","invalid_temp","valve_state","low_main","suction","low","sensor","inhibit"}) do
    fuelData[name]=globalPropertyfa("Strato/777/fuel/"..name)
end
for _,name in ipairs({"invalid_freeze","pointer","balanced","imbalance","armed","remain","manual",
    "in_center","low_center","scavenge_alert","auto_fault","sys_fault","main_fault"}) do
    fuelData[name]=globalPropertyf("Strato/777/fuel/"..name)
end
fuelData.temp=globalPropertyf("Strato/777/cockpit/fuel/temp")
fuelData.min=globalPropertyf("Strato/777/cockpit/fuel/min_temp")
function UpdateFuel(messages)
    if get(fuelSolved)~=1 then return end
    local f=fuelData
    local function alert(b,s) if b then table.insert(messages,s) end end
    alert(get(f.auto_fault)==1,"FUEL AUTO JETTISON")
    alert(get(f.sys_fault)==1,"FUEL JETTISON SYS")
    alert(get(f.low_main,1)+get(f.low_main,2)>0,"FUEL QTY LOW")
    local left,right=get(f.suction,1)==1,get(f.suction,2)==1
    if left and right then alert(true,"FUEL PRESS ENG L+R")
    else alert(left,"FUEL PRESS ENG L") alert(right,"FUEL PRESS ENG R") end
    alert(get(f.imbalance)==1,"FUEL IMBALANCE")
    alert(get(f.in_center)==1,"FUEL IN CENTER")
    alert(get(f.low_center)==1,"FUEL LOW CENTER")
    alert(get(f.main_fault)==1,"FUEL JETTISON MAIN")
    for i,side in ipairs({"L","R"}) do
        alert(get(f.valve_state,i)<0,"FUEL CROSSFEED "..(i==1 and "FWD" or "AFT"))
        alert(get(f.valve_state,i+2)<0,"FUEL JETT NOZZLE "..side)
    end
    for i,label in ipairs({"L FWD","L AFT","CENTER L","CENTER R","R AFT","R FWD"}) do
        local ctr=i==3 or i==4
        local show=not ctr or (get(pumpSelection,i)>.5 and get(f.inhibit,i-2)==0)
        alert(show and get(f.low,i)==1 and get(f.sensor,i)~=3,"FUEL PUMP "..label)
    end
    alert(get(f.scavenge_alert)==1,"FUEL SCAVENGE SYS")
    alert(get(f.invalid_temp,1)==0 and get(f.invalid_freeze)==0 and get(f.temp)<=get(f.min),"FUEL TEMP LOW")
    alert(get(f.valve_state,9)<0,"FUEL VALVE APU")
end

function checkGearDoors()
	n_not_in_pos = 0
	if get(c_time) >= gear_transit_time + 26 then
		for i=2,4 do
			local door_pos = globalPropertyfae("Strato/777/gear/doors", i)
			if get(door_pos) ~= 0 then
				n_not_in_pos = n_not_in_pos + 1
			end
		end
	end
	if n_not_in_pos > 0 then
		return 1
	end
	return 0
end

function CheckOvht(pump_type, messages) --Returns the second line of the overheat message
	names = {"L", "C1", "C2", "R"}
	ovht = {}
	for i=1,4 do
		local pump_ovht = globalPropertyfae("Strato/777/hydraulics/pump/primary/ovht", i)
		if pump_type == 2 then --1 = primary, 2 = demand
			pump_ovht = globalPropertyfae("Strato/777/hydraulics/pump/demand/ovht", i)
		end
		if get(pump_ovht) == 1 then
			msg = ""
			if pump_type == 1 then
				msg = "HYD OVERHEAT PRI " .. names[i]
			else
				msg = "HYD OVERHEAT DEM " .. names[i]
			end
			table.insert(messages, tlen(messages) + 1, msg)
		end
	end
end

-- AMM 29-30-00-004. Do not infer simultaneous failures from a single
-- system pressure or alert on an idle AUTO pump.
local pumpIndications = {
    globalPropertyia("Strato/777/hydraulics/pump/primary/indication"),
    globalPropertyia("Strato/777/hydraulics/pump/demand/indication")
}
function CheckFail(pump_type, messages)
    local group = pump_type == 1 and "PRI " or "DEM "
    for i, name in ipairs({"L", "C1", "C2", "R"}) do
        local sys = GetSysIdx(i)
        local pressure = globalPropertyiae("Strato/777/hydraulics/press", sys)
        local belowIdle = pump_type == 1 and ((i == 1 and get(engine_1_n2) < HYD_EDP_MIN_N2)
            or (i == 4 and get(engine_2_n2) < HYD_EDP_MIN_N2))
        if get(pumpIndications[pump_type], i) == -1 and get(pressure) >= 1200 and not belowIdle then
            table.insert(messages, "HYD PRESS " .. group .. name)
        end
    end
end

function UpdateWindowAdvisory(messages)
	local pos_w_l = globalPropertyfae("Strato/777/windows", 1)
	local pos_w_r = globalPropertyfae("Strato/777/windows", 2)
	UpdateAdvisorySide(messages, "WINDOW FLT DECK L", "WINDOW FLT DECK R", "WINDOWS", pos_w_l, pos_w_r)
end

local atDisconnect = globalPropertyi("Strato/777/autothr/disconnect")
local atFailure = globalPropertyi("sim/operation/failures/rel_servo_thro")
local previousAtDisconnect = false

function UpdateAutoThrCaution(messages)
    if get(atDisconnect) == 1 then table.insert(messages, "AUTOTHROTTLE DISC") end
end

function UpdateAutoThrAdvisory(messages)
    local failed = get(atFailure) == 6
    if get(autothr_arm_l) == 0 or failed then table.insert(messages, "AUTOTHROTTLE L") end
    if get(autothr_arm_r) == 0 or failed then table.insert(messages, "AUTOTHROTTLE R") end
end

function AutoThrottleChanged()
    local caution = get(atDisconnect) == 1
    local changed = caution ~= previousAtDisconnect
    previousAtDisconnect = caution
    return changed, caution and changed
end
function UpdateEntryDoorAdvisory(messages)
	for i=1,5 do
		if get(pax_drs_l_anim, i) > EICAS_DOOR_THRESH then
			table.insert(messages, tlen(messages) + 1, "DOOR ENTRY " .. tostring(i) .. "L")
		end
		if get(pax_drs_r_anim, i) > EICAS_DOOR_THRESH then
			table.insert(messages, tlen(messages) + 1, "DOOR ENTRY " .. tostring(i) .. "R")
		end
	end
end

function UpdateCargoDoorAdvisory(messages)
	for i=1,3 do
		if get(cargo_drs_anim, i) > EICAS_DOOR_THRESH then
			table.insert(messages, tlen(messages) + 1, "DOOR " .. CARGO_DRS_EICAS_NM[i] .. " CARGO")
		end
	end
end

function UpdateSpoilerAdvisory(messages)
	sp_inop = false
	for i, v in ipairs(spoiler_fail) do
		if get(v) == 1 then
			table.insert(messages, tlen(messages) + 1, "SPOILERS")
			break
		end
	end
end

function UpdateStabCutoutAdvisory(messages)
	if get(stab_cutout_R) == 1 then
		table.insert(messages, tlen(messages) + 1, "STABILIZER R")
	end
	if get(stab_cutout_C) == 1 then
		table.insert(messages, tlen(messages) + 1, "STABILIZER C")
	end
end

function UpdateCDUCtrl(messages)
	if get(dsp_ctrl, 1) == 1 or get(dsp_ctrl, 2) == 1 or get(dsp_ctrl, 3) == 1 then
		table.insert(messages, tlen(messages) + 1, "DISPLAY SELECT PNL")
	end
	if get(efis_ctrl, 1) == 1 then
		table.insert(messages, tlen(messages) + 1, "EFIS CONTROL PNL L")
	end
	if get(efis_ctrl, 2) == 1 then
		table.insert(messages, tlen(messages) + 1, "EFIS CONTROL PNL R")
	end
end

function UpdateGearPos()
	local height = 615
	gear_status_pos = {990, 620, 900, 554, 1080, 554} --Coordinates of the bottom left corner of gear status signs for alternate extension
	--If gear has been retracted, weit 10 seconds before we hide the status
	local gear_in_pos = Round(get(nw_actual), 2) ~= 0 or Round(get(mlg_actual_L), 2) ~= 0 or Round(get(mlg_actual_R), 2) ~= 0
	if gear_in_pos == false and handle_past == 1 and Round(get(handle_pos), 2) == 0 then
		gear_display_time = get(c_time)
		handle_past = 0
	end
	if handle_past == 0 and Round(get(handle_pos), 2) ~= 0 then
		handle_past = 1
		if get(altn_gear) == 0 then
			gear_transit_time = get(c_time)
		end
	elseif handle_past == 1 and get(handle_pos) ~= 1 and gear_dn == true then
		if get(altn_gear) == 0 then
			gear_transit_time = get(c_time)
		end
	end
	if get(altn_gear) ~= altn_gear_past then
		if get(altn_gear) == 1 then
			gear_transit_time = get(c_time)
		end
		altn_gear_past = get(altn_gear)
	end
	if gear_in_pos == true or Round(get(handle_pos), 2) ~= 0 or get(c_time) < gear_display_time + 10 or get(altn_gear) == 1 then
		if get(altn_gear)+get(devmode) == 0 then
			--Display simplified gear status if alternate extension isn't used
			local avg_gear_pos = (get(nw_actual) + get(mlg_actual_L) + get(mlg_actual_R)) / 3
			local color = {1, 1, 1}
			local text = ""
			if avg_gear_pos == 0 then
				text = "UP"
				gear_dn = false
			elseif avg_gear_pos == 1 then
				text = "DOWN"
				color = {0, 1, 0}
				gear_dn = true
			else
				gear_dn = false
			end
			DrawRect(970, height, 110, 60, 5, color)
			if text ~= "" then
				drawText(font, 1025, height + 12, text, 50, false, false, TEXT_ALIGN_CENTER, color)
			else
				Stripify(970, height, 110, 60, 6, 5, color)
			end
		else
			--Advanced status displaying
			n_gear_dn = 0
			for i=1,3 do
				local color = {1, 1, 1}
				local text = ""
				local gear_pos = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", i)
				if get(gear_pos) == 0 then
					text = "UP"
				elseif get(gear_pos) == 1 then
					color = {0, 1, 0}
					text = "DN"
					n_gear_dn = n_gear_dn + 1
				end
				DrawRect(gear_status_pos[i*2-1], gear_status_pos[i*2], 70, 50, 5, color)
				if text ~= "" then
					drawText(font, gear_status_pos[i*2-1] + 34, gear_status_pos[i*2] + 7, text, 45, false, false, TEXT_ALIGN_CENTER, color)
				else
					Stripify(gear_status_pos[i*2-1], gear_status_pos[i*2], 70, 50, 4, 5, color)
				end
			end
			if n_gear_dn == 3 then
				gear_dn = true
			else
				gear_dn = false
			end
		end
		drawText(font, 1025, height - 48, "GEAR", 45, false, false, TEXT_ALIGN_CENTER, {0.17, 0.71, 0.83})
	end
end

function Flap_pos2Tape(pos, t_height) --calculates an offset from the top of the flap position bar
	for i=1,7 do
		if FLAP_STGS_DSP[i] > pos then
			local delta = round((FLAP_HDL_DTTS[i] - FLAP_HDL_DTTS[i - 1]) * t_height)
			return round(FLAP_HDL_DTTS[i-1] * t_height + ((pos - FLAP_STGS_DSP[i-1]) / (FLAP_STGS_DSP[i] - FLAP_STGS_DSP[i - 1])) * delta)
		elseif FLAP_STGS_DSP[i] == pos then
			return round(FLAP_HDL_DTTS[i] * t_height)
		end
	end
	return 0
end

function GetSfcHt(h, psc, dfl, psp)
	local cv = Round(psc, 2)
	local ps_rat = 0
	for i=2,tlen(psp) do
		if psp[i] >= cv then
			ps_rat = ps_rat + (cv-psp[i-1])/(psp[i]-psp[i-1])*(dfl[i]-dfl[i-1])
			break
		else
			ps_rat = dfl[i]
		end
	end
	return h*ps_rat
end

function DrawSlatPos(x, y, w, h, psc, clr, lt, is_altn, is_lock)
	local v_offs = 15
	local k_ps = 0.4
	cl_upper = clr
	cl_lwr = CL_DARK_BLUE
	sasl.gl.drawRectangle(x, y, w, h*psc, clr)
	local s_tps = get(slat_tgt)*h
	if lt == 1 then
		sasl.gl.drawTriangle(x, y+h*psc, x+w, y+h*psc, x+w, y+h*psc+v_offs, cl_upper)
		sasl.gl.drawTriangle(x, y, x+w, y, x+w, y+v_offs, cl_lwr)
		if is_altn == 0 and is_lock == 0 then
			sasl.gl.drawWideLine(x-w*k_ps, y+s_tps-w*k_ps*(v_offs/w), x+w, y+s_tps+v_offs, FLP_FR_THCK, clr)
		end
		-- Draw the frame
		if is_altn == 1 then
			for i=0,2 do
				sasl.gl.drawWideLine(x-w*k_ps, y+h*i/2-w*k_ps*(v_offs/w), x, y+h*i/2, FLP_AD_THCK, clr)
			end
		end
		sasl.gl.drawWideLine(x, y, x, y+h, FLP_FR_THCK, clr)
		sasl.gl.drawWideLine(x, y+h, x+w, y+h+v_offs, FLP_FR_THCK, clr)
		sasl.gl.drawWideLine(x+w, y+h+v_offs, x+w, y+v_offs, FLP_FR_THCK, clr)
		sasl.gl.drawWideLine(x+w, y+v_offs, x, y, FLP_FR_THCK, clr)
	else
		sasl.gl.drawTriangle(x, y+h*psc+v_offs, x, y+h*psc, x+w, y+h*psc, cl_upper)
		sasl.gl.drawTriangle(x, y, x+w, y, x, y+v_offs, cl_lwr)
		if is_altn == 0 and is_lock == 0 then
			sasl.gl.drawWideLine(x+w+w*k_ps, y+s_tps-w*k_ps*(v_offs/w), x, y+s_tps+v_offs, FLP_FR_THCK, clr)
		end
		-- Draw the frame
		if is_altn == 1 then
			for i=0,2 do
				sasl.gl.drawWideLine(x+w+w*k_ps, y+h*i/2-w*k_ps*(v_offs/w), x+w, y+h*i/2, FLP_AD_THCK, clr)
			end
		end
		sasl.gl.drawWideLine(x, y+v_offs, x, y+h+v_offs, FLP_FR_THCK, clr)
		sasl.gl.drawWideLine(x, y+h+v_offs, x+w, y+h, FLP_FR_THCK, clr)
		sasl.gl.drawWideLine(x+w, y+h, x+w, y, FLP_FR_THCK, clr)
		sasl.gl.drawWideLine(x+w, y, x, y+v_offs, FLP_FR_THCK, clr)
	end
	
end

function DrawSfcPos(x, y, w, h, psc, clr, dfl, psp)
	sasl.gl.drawRectangle(x, y, w, -GetSfcHt(h, psc, dfl, psp), clr)
end

function DrawFlapSecAltn(st_disp, hdl_idx, hdl_clr, flap_md, slat_md)
	local tape_height_altn = 190
	local altn_hdl_offs = 18

	local handle_on_screen = 415-GetSfcHt(tape_height_altn, hdl_idx, flap_nml_rat, FLAP_STGS)
	local pos_l = get(inbd_flap_L)
	local pos_r = get(inbd_flap_R)
	local pos_slat = (get(slat_1)+get(slat_2))/2
	
	local flp_clr = CL_WHITE
	if flap_md == FLAP_MD_SEC_LOCK then
		flp_clr = CL_AMBER
	end
	local slt_clr = CL_WHITE
	if slat_md == FLAP_MD_SEC_LOCK then
		slt_clr = CL_AMBER
	end
	local is_altn = 0
	local is_slat_lock = 0
	if flap_md == FLAP_MD_ALTN or slat_md == FLAP_MD_ALTN then
		is_altn = 1
	end
	if slat_md == FLAP_MD_SEC_LOCK then
		is_slat_lock = 1
	end

	DrawRect(944, 415, 50, tape_height_altn, FLP_FR_THCK, flp_clr, false)
	DrawRect(1064, 415, 50, tape_height_altn, FLP_FR_THCK, flp_clr, false)
	DrawSfcPos(944, 415, 50, tape_height_altn, pos_l, flp_clr, flap_nml_rat, FLAP_STGS)
	DrawSfcPos(1064, 415, 50, tape_height_altn, pos_r, flp_clr, flap_nml_rat, FLAP_STGS)

	if is_altn == 0 then
		sasl.gl.drawWideLine(944-altn_hdl_offs, handle_on_screen, 994, handle_on_screen, 6, hdl_clr)
		sasl.gl.drawWideLine(1064, handle_on_screen, 1114+altn_hdl_offs, handle_on_screen, 6, hdl_clr)
	else
		for i=0,5 do
			local cps = 415-tape_height_altn*i/5
			sasl.gl.drawWideLine(944-altn_hdl_offs, cps, 944, cps, FLP_AD_THCK, CL_WHITE)
			sasl.gl.drawWideLine(1114, cps, 1114+altn_hdl_offs, cps, FLP_AD_THCK, CL_WHITE)
			if i == 1 then
				drawText(font, 1151, cps - 15, "5", 45, false, false, TEXT_ALIGN_LEFT, hdl_clr)
				drawText(font, 910, cps - 15, "5", 45, false, false, TEXT_ALIGN_RIGHT, hdl_clr)
			elseif i == 3 then
				drawText(font, 1151, cps - 15, "20", 45, false, false, TEXT_ALIGN_LEFT, hdl_clr)
				drawText(font, 910, cps - 15, "20", 45, false, false, TEXT_ALIGN_RIGHT, hdl_clr)
			end
		end
	end
	
	DrawSlatPos(944, 440, 50, 70, pos_slat, slt_clr, 1, is_altn, is_slat_lock)
	DrawSlatPos(1064, 440, 50, 70, pos_slat, slt_clr, 0, is_altn, is_slat_lock)

	if is_altn == 0 then
		if hdl_idx ~= 0 then
			drawText(font, 1141, handle_on_screen - 15, tostring(st_disp), 45, false, false, TEXT_ALIGN_LEFT, hdl_clr)
		else
			drawText(font, 1141, handle_on_screen - 15, "UP", 45, false, false, TEXT_ALIGN_LEFT, hdl_clr)
		end
	end
	
	for i=1,5 do --Draw flaps text vertically
		drawText(font, 1020, 430 - 35 * (i - 1), FLP_TXT_LIST[i], 40, false, false, TEXT_ALIGN_LEFT, {0.17, 0.71, 0.83})
	end
end

function UpdateFlaps() --this is for updating flap position on eicas
	local tape_height = 300
	local ftx_x = 965
	local handle_color = {0, 1, 0}
	local magenta = {0.94, 0.57, 1}
	
	local hdl_idx = indexGR(FLAP_HDL_DTTS, get(flap_handle), 2)
	--print(hdl_idx, get(flap_handle))
	local setting = FLAP_STGS[hdl_idx]
	local setting_disp = FLAP_STGS_DSP[hdl_idx]
	local cur_flap = 0
	local cur_md_fp = get(flap_mode)
	local cur_md_st = get(slat_mode)

	local avg_slat = (get(slat_1)+get(slat_2))/2

	local draw_pri = 0
	if get(devmode) == 0 then
		if cur_md_fp == FLAP_MD_PRI and cur_md_st == FLAP_MD_PRI then
			draw_pri = 1
		end
	else
		cur_md_fp = FLAP_MD_SEC
		cur_md_st = FLAP_MD_SEC
	end

	if draw_pri == 1 then
		cur_flap = get(flaps)+avg_slat
		setting = FLAP_STGS_CMB[hdl_idx]
	else
		cur_flap = get(flaps)
	end
	if cur_flap ~= flaps_past then
		if cur_flap <= 0.001 then
			flap_retract_time = get(c_time)
		end
		flaps_past = cur_flap
	end

	if math.abs(cur_flap - setting) > 0.0002 then
		handle_color = magenta
	else
		handle_color = {0, 1, 0}
	end

	if setting > 0 or cur_flap > 0.01 or get(c_time) < flap_retract_time + 10 or draw_pri ~= 1 then
		if draw_pri == 1 then
			local handle_on_screen = 530-GetSfcHt(tape_height, setting, flap_nml_rat, FLAP_STGS_CMB)
			DrawRect(1000, 530, 50, tape_height, FLP_FR_THCK, CL_WHITE, false)
			DrawSfcPos(1000, 530, 50, tape_height, cur_flap, CL_WHITE, flap_nml_rat, FLAP_STGS_CMB)
			sasl.gl.drawWideLine(990, handle_on_screen, 1060, handle_on_screen, 6, handle_color)
			if setting ~= 0 then
				drawText(font, 1070, handle_on_screen - 15, tostring(setting_disp), 45, false, false, TEXT_ALIGN_LEFT, handle_color)
			else
				drawText(font, 1070, handle_on_screen - 15, "UP", 45, false, false, TEXT_ALIGN_LEFT, handle_color)
			end
			for i=1,5 do --Draw flaps text vertically
				drawText(font, 965, 430 - 35 * (i - 1), FLP_TXT_LIST[i], 40, false, false, TEXT_ALIGN_LEFT, {0.17, 0.71, 0.83})
			end
		else
			DrawFlapSecAltn(setting_disp, setting, handle_color, cur_md_fp, cur_md_st)
		end
	end
end

include("EICAS/UPPER/pressurization.lua")
include("EICAS/UPPER/ice.lua")
local controlTest=globalPropertyf("Strato/777/controls/fire_test_result")
local controlPos=globalPropertyfa("Strato/777/controls/position")
local smoke=globalPropertyfa("Strato/777/controls/cargo_alarm")
local shutoffs=globalPropertyia("Strato/777/hydraulics/flight_control_closed")
function UpdateEicasWarnings(messages, conf_warn)
    if get(smoke,1)==1 then table.insert(messages,"FIRE CARGO FWD") end
    if get(smoke,2)==1 then table.insert(messages,"FIRE CARGO AFT") end
    local stage=get(controlTest)
    if stage>0 then table.insert(messages,({"FIRE TEST IN PROG","FIRE TEST PASS","FIRE TEST FAIL"})[stage]) end
    if get(controlPos,186)==1 or get(controlPos,187)==1 then table.insert(messages,"EVACUATION") end
    PressureMessages(messages,2)
	local ths_min_val_conv = THS_greenband_min_val * (2/15)-1
	local ths_max_val_conv = THS_greenband_max_val * (2/15)-1
	local avg_cas = (get(cas_pilot) + get(cas_copilot)) / 2
	local avg_ra = (get(ra_pilot) + get(ra_copilot)) / 2
	local to_flaps = {9, 15, 20}
	local tmp_warns = {}
	local n_config_warnings = 0
	if get(on_ground) == 0 then
		if avg_cas < get(stall_speed) then
			table.insert(messages, tlen(messages) + 1, "STALL")
		elseif avg_cas > get(max_allowable) then
			table.insert(messages, tlen(messages) + 1, "OVERSPEED")
		end
		if get(ap_disc) == 1 then
			table.insert(messages, tlen(messages) + 1, "AUTOPILOT DISC")
		end
	else
		--Config warnings
		if get(throttle_L) > 0.5 or get(throttle_R) > 0.5 then
			local idx = indexOf(to_flaps, get(flaps), 1)
			if get(spoiler_handle) < 0 then
				table.insert(tmp_warns, tlen(tmp_warns) + 1, "CONFIG SPOILERS")
				n_config_warnings = n_config_warnings + 1
			end
			if get(stab_trim) < ths_min_val_conv or get(stab_trim) > ths_max_val_conv then
				table.insert(tmp_warns, tlen(tmp_warns) + 1, "CONFIG STABILIZER")
				n_config_warnings = n_config_warnings + 1
			end
			if get(park_brake_valve) == 1 then
				table.insert(tmp_warns, tlen(tmp_warns) + 1, "CONFIG PARKING BRAKE")
				n_config_warnings = n_config_warnings + 1
			end
			if get(main_s_locked) == 0 then
				table.insert(tmp_warns, tlen(tmp_warns) + 1, "CONFIG GEAR STEERING")
				n_config_warnings = n_config_warnings + 1
			end
			if idx == nil then
				table.insert(tmp_warns, tlen(tmp_warns) + 1, "CONFIG FLAPS")
				n_config_warnings = n_config_warnings + 1
			end
		end
	end
	if (get(c_time) >= conf_time + 10 and n_conf_warns_past == 0) or n_config_warnings > 0 then
		conf_warn = tmp_warns
		conf_time = get(c_time)
	end
	n_conf_warns_past = n_config_warnings
	for k in pairs(conf_warn) do
		table.insert(messages, tlen(messages) + 1, conf_warn[k])
	end
	if avg_ra < 800 and get(throttle_pos) < 0.05 and gear_dn == false and get(controlPos,62)~=1 then
		table.insert(messages, tlen(messages) + 1, "CONFIG GEAR")
	end
	if IsShutDown() == 0 then
		if get(sys_C_press) < 900 and get(sys_R_press) < 900 and get(stab_cutout_C) * get(stab_cutout_R) == 0 then
			if get(c_time) > stab_time_no_pwr + 5 then
				table.insert(messages, tlen(messages) + 1, "STABILIZER")
			end
		else
			stab_time_no_pwr = get(c_time)
		end
	end
	
	return conf_warn
end

-- FCOM 13.30.1-2. Use individual advisories. Combined quantity
-- cautions require the optional AIMS BP2005 configuration.
local quantityStatus = globalPropertyia("Strato/777/hydraulics/qty_status")
local ratDeployed=globalPropertyi("Strato/777/hydraulics/rat/unlocked")
local reserveAdvisory=globalPropertyi("Strato/777/hydraulics/reserve_alert")
local tempPri=globalPropertyia("Strato/777/hydraulics/pump/primary/temperature_fault")
local tempDem=globalPropertyia("Strato/777/hydraulics/pump/demand/temperature_fault")
local function quantityAdvisories(messages)
    if get(ratDeployed)==1 then table.insert(messages,"RAT UNLOCKED") end
    if get(reserveAdvisory)==1 then table.insert(messages,"RESERVE BRAKES/STRG") end
    for i,name in ipairs({"L","C1","C2","R"}) do
        if get(tempPri,i)==1 then table.insert(messages,"HYD TEMP IND PRI "..name) end
        if get(tempDem,i)==1 then table.insert(messages,"HYD TEMP IND DEM "..name) end
    end
    for i, name in ipairs({"L", "C", "R"}) do
        if get(quantityStatus, i) == 1 then table.insert(messages, "HYD QTY LOW " .. name) end
    end
end

-- FCOM 2.50. Passenger configuration. Keep an active leak above
-- advisories and change it to a retained loss only after cooling.
local airPage={}
for _,key in ipairs({"isolation_valves_sw_pos","isolation_valves_status","isln_failed","bleed_alert",
    "leak","loss","pack_fault","pack_standby","pack_trim_sw_pos","trim_fault","pack_valves_status"}) do
    airPage[key]=globalPropertyfa("Strato/777/air/"..key)
end
airPage.ready=globalPropertyf("Strato/777/air/ready")
airPage.recirc=globalPropertyfa("Strato/777/air/recirc_select")
airPage.apuPack=globalPropertyf("Strato/777/air/apu_state")
airPage.inhibit=globalPropertyf("Strato/777/air/airflow_inhibit")
local function airAlerts(messages,cautions)
    local a=airPage
    if get(a.ready)~=1 then return end
    local function add(s) table.insert(messages,tlen(messages)+1,s) end
    local function down(i)
        return get(a.pack_fault,i)==1 or get(a.pack_trim_sw_pos,i==1 and 1 or 4)==0 or
            (get(a.inhibit)==0 and get(a.pack_valves_status,i)==0 and get(a.pack_standby,i)==0)
    end
    local both=down(1) and down(2)
    if cautions then
        for i,loc in ipairs({"L","BODY","R","STRUT L","STRUT R"}) do
            if get(a.leak,i)==1 then add("BLEED LEAK "..loc) end
        end
        if both then add("PACK L+R") end
        return
    end
    if get(a.loss,2)==1 and get(a.leak,2)==0 then add("BLEED LOSS BODY") end
    for i,side in ipairs({"L","R"}) do
        local wing=2*i-1
        if get(a.loss,wing)==1 and get(a.leak,wing)==0 then add("BLEED LOSS WING "..side) end
        if get(a.bleed_alert,i)==1 or (get(a.loss,i+3)==1 and get(a.leak,i+3)==0) then
            add("BLEED OFF ENG "..side)
        end
        if not both and down(i) and not (i==2 and get(a.apuPack)==2) then add("PACK "..side) end
        if get(a.pack_standby,i)==1 then add("PACK MODE "..side) end
        if get(a.trim_fault,i)==1 or get(a.pack_trim_sw_pos,i+1)==0 then add("TRIM AIR "..side) end
    end
    if get(a.bleed_alert,3)==1 then add("BLEED OFF APU") end
    for i,side in ipairs({"L","C","R"}) do
        if get(a.isln_failed,i)==1 or get(a.isolation_valves_sw_pos,i)==0 then
            local position=get(a.isolation_valves_status,i)==1 and "OPEN " or "CLOSED "
            add("BLEED ISLN "..position..side)
        end
    end
end

local autoOff=globalPropertyf("Strato/777/engines/auto_off")
local startFault=globalPropertyfa("Strato/777/engines/start_fault")
local startPrior=0
local skidFault=globalPropertyi("Strato/777/failures/gear/normal_antiskid")
local brakeMode=globalPropertyi("Strato/777/gear/shuttle_valve")
function UpdateEicasAdvisory(messages)
    if get(switchStatus,2)==1 then table.insert(messages,"BOTTLE DISCH CARGO") end
    if get(switchStatus,13)==1 then table.insert(messages,"GND PROX SYS") end
    for j=1,6 do
        if get(shutoffs,j)==1 then table.insert(messages,"FLT CONTROL VALVE");break end
    end
    if get(skidFault)==1 and get(brakeMode)==3 then table.insert(messages,"ANTISKID") end
    if get(autoOff)==1 then table.insert(messages,"ENG AUTOSTART OFF") end
    if get(startFault,1)==1 then table.insert(messages,"ENG AUTOSTART L") end
    if get(startFault,2)==1 then table.insert(messages,"ENG AUTOSTART R") end
    PressureMessages(messages,1)
    IceMessages(messages,true)
    airAlerts(messages,true)
	local avg_cas = (get(cas_pilot) + get(cas_copilot)) / 2
	local avg_ra = (get(ra_pilot) + get(ra_copilot)) / 2
	local nest_strg = ""
	--Update cautions
	UpdateAutoThrCaution(messages)
	UpdateAutoThrAdvisory(messages)
	if get(alt_alert) == 1 then
		table.insert(messages, tlen(messages) + 1, "ALTITUDE ALERT")
	end
	if get(afDegrade)==1 then table.insert(messages,"AUTOPILOT") end
	if get(afNoTriple)==2 then table.insert(messages,"NO LAND 3") end
	if get(ap_disc_bar) == 1 or get(afUnavailable)==2 then
		table.insert(messages, tlen(messages) + 1, "NO AUTOLAND")
	end
	if get(fbw_mode) == 2 then
		table.insert(messages, tlen(messages) + 1, "FLIGHT CONTROL MODE")
	elseif get(fbw_mode) == 3 then
		table.insert(messages, tlen(messages) + 1, "PRI FLIGHT COMPUTERS")
	end
	local flap_md = get(flap_mode)
	local slat_md = get(slat_mode)
	if flap_md == FLAP_MD_ALTN then
		table.insert(messages, tlen(messages) + 1, "FLAP/SLAT CONTROL")
	end
	if flap_md == FLAP_MD_SEC_LOCK or flap_md == FLAP_MD_SEC then
		table.insert(messages, tlen(messages) + 1, "FLAPS PRIMARY FAIL")
	end
	if slat_md == FLAP_MD_SEC_LOCK or slat_md == FLAP_MD_SEC then
		table.insert(messages, tlen(messages) + 1, "SLATS PRIMARY FAIL")
	end
	if get(flap_mode) == FLAP_MD_SEC_LOCK then
		table.insert(messages, tlen(messages) + 1, "FLAPS DRIVE")
	end
	if get(slat_mode) == FLAP_MD_SEC_LOCK then
		table.insert(messages, tlen(messages) + 1, "SLATS DRIVE")
	end
	if avg_cas < get(manuever_speed) and avg_cas > get(stall_speed) and get(on_ground) == 0 then
		table.insert(messages, tlen(messages) + 1, "AIRSPEED LOW")
	end
	
	UpdateElec(messages)
	UpdateEntryDoorAdvisory(messages)
	UpdateCargoDoorAdvisory(messages)
	UpdatePress(messages)
	quantityAdvisories(messages)
	UpdateFuel(messages)
    PressureMessages(messages,0)
    IceMessages(messages,false)
    if get(afNoTriple)==1 then table.insert(messages,"NO LAND 3") end
    if get(afUnavailable)==1 and get(ap_disc_bar)~=1 then table.insert(messages,"NO AUTOLAND") end
    airAlerts(messages,false)

	if get(spoiler_handle) > 0 then
		if avg_ra > 15 and (avg_ra < 800 or get(flap_handle) >= 0.5 or get(throttle_pos) > 0.1) then
			table.insert(messages, tlen(messages) + 1, "SPEEDBRAKE EXTENDED")
		end
	end
	if get(tac_fail) == 1 then
		table.insert(messages, tlen(messages) + 1, "THRUST ASYM COMP")
	end
	if get(autobrk_mode) == ABRK_MD_DISARM then
		table.insert(messages, tlen(messages) + 1, "AUTOBRAKE")
	end
	UpdateStabCutoutAdvisory(messages)
	local door_stat = checkGearDoors()
	if door_stat == 1 then
		table.insert(messages, tlen(messages) + 1, "GEAR DOOR")
	end
	if get(acc) == 1 then
		table.insert(messages, tlen(messages) + 1, "BRAKE SOURCE")
	end
	if get(stab_cutout_C) * get(stab_cutout_R) == 1  then
		table.insert(messages, tlen(messages) + 1, "STABILIZER CUTOUT")
	end
	UpdateSpoilerAdvisory(messages)
	if get(pressure_C) < 1200 or (get(fbw_mode) > 1 and get(fbw_self_test) == 0) then
		table.insert(messages, tlen(messages) + 1, "AUTO SPEEDBRAKE")
	end
	if get(eicas_tire_press) == 1 then
		table.insert(messages, tlen(messages) + 1, "TIRE PRESS")
	end
	if get(eicas_brake_temp) == 1 then
		table.insert(messages, tlen(messages) + 1, "BRAKE TEMP")
	end
	UpdateCDUCtrl(messages)
	CheckFail(1, messages)
	CheckFail(2, messages)
	CheckOvht(1, messages)
	CheckOvht(2, messages)
	--window advisory
	UpdateWindowAdvisory(messages)
end

function UpdateMemo(messages, msg_avail)
	local c_avail = msg_avail
    if c_avail>0 and get(airPage.ready)==1 and (get(airPage.recirc,1)==0 or get(airPage.recirc,2)==0) then
        table.insert(messages,1,"RECIRC FANS OFF")
        c_avail=c_avail-1
    end
    if get(solved)==1 and get(apuShutdown)==0 and get(apuSpeed)>=95 and c_avail>0 then
        table.insert(messages,1,"APU RUNNING")
        c_avail=c_avail-1
    end
	if get(park_brake_valve) ~= park_brake_past then
		if not park_brake_time_set then
			park_brake_time = get(c_time)
			park_brake_time_set = true
		elseif park_brake_time_set and get(c_time) > park_brake_time + 1 then
			park_brake_past = get(park_brake_valve)
			park_brake_time_set = false
		end
	end
	if park_brake_past == 1 and c_avail >= 1 then
		table.insert(messages, 1, "PARKING BRAKE SET")
		c_avail = c_avail - 1
	end
	if get(spoiler_handle) < 0 and c_avail >= 1 then
		table.insert(messages, 1, "SPEEDBRAKE ARMED")
		c_avail = c_avail - 1
	end
	local abrk_str = ABRK_MODE_STRS[get(autobrk_mode)+3]
	if abrk_str ~= "" and c_avail >= 1 then
		table.insert(messages, 1, "AUTOBRAKE " .. abrk_str)
		c_avail = c_avail - 1
	end
	if c_avail >= 1 then
		if get(no_smok) ~= PASS_SGN_ON and get(pass_sgn) == PASS_SGN_ON then
			table.insert(messages, 1, "SEATBELTS ON")
			c_avail = c_avail - 1
		elseif get(no_smok) == PASS_SGN_ON and get(pass_sgn) ~= PASS_SGN_ON then
			table.insert(messages, 1, "NO SMOKING ON")
			c_avail = c_avail - 1
		elseif get(no_smok) == PASS_SGN_ON and get(pass_sgn) == PASS_SGN_ON then
			table.insert(messages, 1, "PASS SIGNS ON")
			c_avail = c_avail - 1
		end
	end
	local has_doors_auto = 0
	local has_doors_man = 0
	for i=1,4 do
		if get(pax_drs_arm_l, i)+get(pax_drs_arm_r, i) >= 1 then
			has_doors_auto = 1
		end
		if get(pax_drs_arm_l, i)+get(pax_drs_arm_r, i) ~= 2 then
			has_doors_man = 1
		end
	end
	if get(on_ground) == 1 and get(throttle_pos) < 0.5 and c_avail >= 1 then
		if has_doors_auto == 1 and has_doors_man == 0 then
			table.insert(messages, 1, "DOORS AUTO")
		elseif has_doors_auto == 0 and has_doors_man == 1 then
			table.insert(messages, 1, "DOORS MANUAL")
		else
			table.insert(messages, 1, "DOORS AUTO/MANUAL")
		end
	end
end

local highLiftAmber={}
local function advisoryOnly(message)
    if message=="FLT CONTROL VALVE" or message=="BOTTLE DISCH CARGO" or message=="GND PROX SYS" then return true end
    if message=="BRAKE TEMP" or message=="TIRE PRESS" or message=="ANTISKID" or message=="ENG AUTOSTART OFF" or (message=="NO LAND 3" and get(afNoTriple)==1) or (message=="NO AUTOLAND" and get(afUnavailable)==1 and get(ap_disc_bar)~=1) or IceAdvisory(message) or message=="LANDING ALTITUDE" or message:match("^OUTFLOW VALVE ") or
                (message:match("^BLEED ") and not message:match("^BLEED LEAK ")) or
                (message:match("^PACK ") and message~="PACK L+R") or message:match("^TRIM AIR ") or
                (message:match("^FUEL ") and not fuelCaution[message]) or (message:match("^ELEC ") and not message:match("^ELEC AC BUS ")) or message=="MAIN BATTERY DISCH" or message=="APU SHUTDOWN"
                or message == "AUTOTHROTTLE L" or message == "AUTOTHROTTLE R"
                or message=="RAT UNLOCKED" or message=="RESERVE BRAKES/STRG" or message:match("^HYD TEMP IND ")
                or message:match("^HYD QTY LOW ") or message:match("^HYD OVERHEAT ")
                or message:match("^HYD PRESS PRI ") or message:match("^HYD PRESS DEM ") then return true end
    return false
end
local function countCautions(messages)
    local count=0
    for _,message in ipairs(messages) do
        if not advisoryOnly(message) then count=count+1 end
    end
    return count
end
function DisplayMessages(messages, offset, color, step, start_p, end_p)
	if end_p >= start_p then
		local idxmin = 100000
		for i, v in ipairs(adv_main) do
			local tmp = indexOf(messages, v)
			if tmp ~= nil then
				idxmin = math.min(idxmin, tmp)
			end
		end
		for i=1,end_p - start_p + 1 do
			local curr_idx = start_p + i - 1
			local curr_msg = messages[curr_idx]
			if curr_idx > idxmin then
				curr_msg = " "..curr_msg
			end
			drawText(font, 830, offset - step * (i - 1), curr_msg, 50, false, false, TEXT_ALIGN_LEFT, (highLiftAmber[messages[curr_idx]] or messages[curr_idx]:match("^FUEL ") or messages[curr_idx]:match("^ELEC ") or messages[curr_idx]=="MAIN BATTERY DISCH" or messages[curr_idx]=="APU SHUTDOWN" or messages[curr_idx]=="RAT UNLOCKED" or messages[curr_idx]=="RESERVE BRAKES/STRG" or messages[curr_idx]:match("^HYD ")) and CL_AMBER or color)
		end
	end
end

function UpdateCautionLights(n_advisories, n_warnings)
	if n_advisories ~= n_adv_last and n_advisories ~= 0 then
		set(lt_caut_cap, 1)
		set(lt_caut_fo, 1)
	elseif n_advisories == 0 then
		set(lt_caut_cap, 0)
		set(lt_caut_fo, 0)
	end
	if n_warnings ~= 0 then
		set(lt_warn_cap, 1)
		set(lt_warn_fo, 1)
	else
		set(lt_warn_cap, 0)
		set(lt_warn_fo, 0)
	end
	n_adv_last = n_advisories
end

local elecReady=globalPropertyf("Strato/777/electrical/ready")
local instrumentBus=globalPropertyfa("Strato/777/electrical/instruments")
local pounds=globalPropertyf("Strato/777/lbs_kgs")
local faceColor={0,0,0}
local function drawFuelData(expand,center)
    local f=fuelData
    local lb=get(pounds)==1
    local k=lb and .00220462262185 or .001
    local function text(x,y,s,size,c,align)
        drawText(font,x,y,s,size,false,false,align or TEXT_ALIGN_CENTER,c or CL_WHITE)
    end
    -- The baked FUEL QTY, TOTAL and TEMP artwork is replaced only here.
    sasl.gl.drawRectangle(863,0,498,219,faceColor)
    local valid=get(f.invalid_qty,1)+get(f.invalid_qty,2)+get(f.invalid_qty,3)==0
    local cyan={.27,.84,1}
    if expand or not valid or get(f.balanced)==1 or get(f.low_center)==1 then
        text(1118,177,get(f.balanced)==1 and "FUEL BALANCED" or "FUEL QTY",34,get(f.balanced)==1 and CL_WHITE or cyan)
        for i,x in ipairs({945,1118,1290}) do
            local warn=i==2 and (center or get(f.low_center)==1) or i~=2 and get(f.low_main,i==1 and 1 or 2)==1
            if get(f.invalid_qty,i)==0 then text(x,126,string.format("%.1f",get(f.quantity,i)*k),43,warn and CL_AMBER or CL_WHITE) end
        end
        local ptr=get(f.pointer)
        if ptr~=0 then
            local x=1118+ptr*84
            sasl.gl.drawTriangle(x+ptr*13,143,x-ptr*9,155,x-ptr*9,131,get(f.imbalance)==1 and CL_AMBER or CL_WHITE)
        end
    end
    text(881,71,"TOTAL FUEL",36,cyan,TEXT_ALIGN_LEFT)
    if valid then text(1168,69,string.format("%.1f",(get(f.quantity,1)+get(f.quantity,2)+get(f.quantity,3))*k),45) end
    text(1304,86,lb and "LBS X" or "KGS X",29,cyan)
    text(1304,53,"1000",29,cyan)
    if get(f.armed)==1 then
        text(881,14,"TO REMAIN",36,cyan,TEXT_ALIGN_LEFT)
        text(1168,14,string.format("%.1f",get(f.remain)*k),45)
        text(1304,14,get(f.manual)==1 and "MAN" or "MLW",34,cyan)
    else
        text(1030,14,"TEMP",36,cyan)
        if get(f.invalid_temp,1)==0 then
            local t=get(f.temp)
            text(1168,14,string.format("%+.0f C",t),41,(t>=55 or (get(f.invalid_freeze)==0 and t<=get(f.min))) and CL_AMBER or CL_WHITE)
        end
    end
end

local apuPackMode=globalPropertyf("Strato/777/air/apu_state")
local ratingIndex=globalPropertyf("Strato/777/engines/rating_mode")
local reverse=globalPropertyfa("sim/flightmodel2/engines/thrust_reverser_deploy_ratio")
function DrawUpperData(msgs)
    local mode=({"TO","CLB","CLB","GA"})[get(ratingIndex)]
    if mode=="TO" and get(apuPackMode)==2 then mode="A-TO" end
    if mode and get(reverse,1)==0 and get(reverse,2)==0 then
        drawText(font,352,1224,mode,44,false,false,TEXT_ALIGN_CENTER,CL_GREEN)
    end
    DrawPressure()
    DrawIce()
end
function draw()
    -- Upper center DU is on the captain's instrument bus, including standby.
    if get(elecReady)==1 and get(instrumentBus,1)<18 then
        sasl.gl.drawRectangle(0,0,1365,1365,{0,0,0})
        return
    end
    if get(fuelSolved)==1 then
        local f=fuelData
        drawFuelData(get(f.armed)==1 or get(f.imbalance)==1 or get(f.in_center)==1
            or get(f.low_main,1)==1 or get(f.low_main,2)==1 or get(f.pointer)~=0,get(f.in_center)==1)
    end
	UpdateWindows()
	local offset = 1275
	local n_dsp = 0
	local curr_end = 0
	local n_warnings = 0
	local n_advisories = 0
	local warnings = {}
	local advisories = {}
	local memo = {}

	if get(elecReady)==1 or get(bus_volts)>0 then
		UpdateGearPos()
		UpdateFlaps()
		conf_warns_past = UpdateEicasWarnings(warnings, conf_warns_past)
		local changed,newCaution=false,false
        local pChanged,pCaution=PressureChanged()
        changed,newCaution=changed or pChanged,newCaution or pCaution
        local iChanged,iCaution=IceChanged()
        changed,newCaution=changed or iChanged,newCaution or iCaution
        local atChanged,atCaution=AutoThrottleChanged()
        changed,newCaution=changed or atChanged,newCaution or atCaution
        local currentStart=get(startFault,1)+2*get(startFault,2)+4*get(autoOff)
        changed=changed or startPrior~=currentStart
        newCaution=newCaution or (currentStart%2==1 and startPrior%2==0)
            or (currentStart%4>=2 and startPrior%4<2)
        startPrior=currentStart
        local afNow=get(afDegrade)+2*get(afUnavailable)
        changed=changed or afNow~=afPrior
        newCaution=newCaution or (afNow%2==1 and afPrior%2==0) or (afNow>=4 and afPrior<4)
        changed=changed or get(afNoTriple)~=afTriplePrior
        newCaution=newCaution or (get(afNoTriple)==2 and afTriplePrior~=2)
        afPrior,afTriplePrior=afNow,get(afNoTriple)
        if newCaution then
            set(canc,0)
            set(lt_caut_cap,1)
            set(lt_caut_fo,1)
        end
        if changed or get(c_time) >= tmp1 + 1 then
			UpdateEicasAdvisory(advisories)
			advisories_past = advisories
		end
		n_warnings = tlen(warnings)
		n_advisories = tlen(advisories_past)
		n_dsp = n_advisories + n_warnings

		DrawUpperData(advisories_past)
        UpdateCautionLights(countCautions(advisories_past), n_warnings)

		UpdateMemo(memo, 11 - n_dsp)
		UpdateCanc(n_advisories, n_warnings)
		DisplayMessages(warnings, offset, {1, 0, 0}, 50, 1, n_warnings)
		offset = offset - 50 * n_warnings
		if get(canc) == 0 or get(recall_past) == 1 then
			if n_dsp > 11 then
				local curr_pg = math.floor(advisories_start / (11 - n_warnings)) + 1
				drawText(font, 1280, 740, "PG "..tostring(curr_pg), 30, false, false, TEXT_ALIGN_CENTER, {1, 1, 1})
			end
			if n_dsp - advisories_start < 10 then
				curr_end = n_dsp - n_warnings
			else
				curr_end = advisories_start + 10 - n_warnings
			end
			DisplayMessages(advisories_past, offset, {1, 0.96, 0.07}, 50, advisories_start, curr_end)
		end
		DisplayMessages(memo, 775, {1, 1, 1}, -50, 1, tlen(memo))
		if get(recall_past) == 1 and get(canc) == 1 then
			drawText(font, 830, 740, "RECALL", 30, false, false, TEXT_ALIGN_LEFT, {1, 1, 1})
		end
		if get(flap_load_relief) == 1 then
			drawText(font, 1130, 380, "LOAD", 50, false, false, TEXT_ALIGN_LEFT, {1, 1, 1})
			drawText(font, 1130, 330, "RELIEF", 50, false, false, TEXT_ALIGN_LEFT, {1, 1, 1})
		end
		if get(c_time) >= tmp1 + 2 then
			tmp1 = get(c_time)
		end
	end
end
