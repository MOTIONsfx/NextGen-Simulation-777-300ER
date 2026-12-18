--[[ 
*****************************************************************************************
* Script Name: Fuel System
* Author Name: nathroxer
* Script Description: Init script for fuel system and jettison controls
*****************************************************************************************
--]]

--replace create_command
function deferred_command(name, desc, nilFunc)
    c = XLuaCreateCommand(name, desc)
    return nil --make_command_obj(c)
end

--replace create_dataref
function deferred_dataref(name, type, notifier)
    dref = XLuaCreateDataRef(name, type, "yes", notifier)
    return wrap_dref_any(dref, type)
end

--*************************************************************************************--
--**                             CREATE CUSTOM DATAREFS                              **--
--*************************************************************************************--

B777DR_spar_valve                               = deferred_dataref("Strato/777/cockpit/fuel/spar_valve_open", "array[2]") --0 = L, 1 = R

B777DR_ovhd_fuel_button_pos                     = deferred_dataref("Strato/777/cockpit/ovhd/fuel/position", "array[11]")
B777DR_ovhd_fuel_button_target                  = deferred_dataref("Strato/777/cockpit/ovhd/fuel/target", "array[11]")
B777DR_fuel_cutoff_switch_target                = deferred_dataref("Strato/777/cockpit/ovhd/fuel/cutoff_switch_target", "array[2]") --0 = L, 1 = R
B777DR_fuel_cutoff_switch_pos                   = deferred_dataref("Strato/777/cockpit/ovhd/fuel/cutoff_switch_position", "array[2]") --0 = L, 1 = R
B777DR_fuel_pump_powered                        = deferred_dataref("Strato/777/cockpit/fuel/pump/powered", "array[6]") --0 = L fwd, 1 = L aft, 2 = CTR L, 3 = CTR R, 4 = R aft, 5 = R fwd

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
B777DR_crossfeed_dir                           = deferred_dataref("Strato/777/cockpit/fuel/crossfeed/dir", "array[2]") --0 norm, 1 left-right, 2 right-left
B777DR_crossfeed_active                        = deferred_dataref("Strato/777/cockpit/fuel/crossfeed/active", "number") --0 = no crossfeed, 1 = fwd crossfeed, 2 = aft crossfeed
B777DR_crossfeed_open                          = deferred_dataref("Strato/777/cockpit/fuel/crossfeed/open", "array[2]") --0 = no crossfeed, 1 = fwd, 2 = aft
B777DR_apu_active                              = deferred_dataref("Strato/777/cockpit/fuel/apu/active", "number") --0 = APU on, 1 = APU off
B777DR_apu_synoptic                            = deferred_dataref("Strato/777/cockpit/fuel/apu/synoptic", "number") --0 = APU off, 1 = APU on
B777DR_min_fuel_temp                           = deferred_dataref("Strato/777/cockpit/fuel/min_temp", "number") --minimum fuel temperature for APU operation
B777DR_fuel_temp                               = deferred_dataref("Strato/777/cockpit/fuel/temp", "number") --fuel temperature

--*************************************************************************************--
-- Pumps 0..5 use the original order. 6 DC, 7/8 main jettison.
-- Valves 0/1 FWD/AFT, 2/3 nozzles, 4/5 isolation, 6/7 spar, 8 APU, 9 DC isolation.
deferred_dataref("Strato/777/fuel/ready", "number")
deferred_dataref("Strato/777/fuel/quantity", "array[3]")
deferred_dataref("Strato/777/fuel/invalid_qty", "array[3]")
deferred_dataref("Strato/777/fuel/invalid_temp", "array[2]")
deferred_dataref("Strato/777/fuel/freeze_c", "number")
deferred_dataref("Strato/777/fuel/fmc_min_c", "number")
deferred_dataref("Strato/777/fuel/invalid_freeze", "number")
deferred_dataref("Strato/777/fuel/demand", "array[9]")
deferred_dataref("Strato/777/fuel/motor", "array[9]")
deferred_dataref("Strato/777/fuel/psi", "array[9]")
deferred_dataref("Strato/777/fuel/low", "array[9]")
deferred_dataref("Strato/777/fuel/indication", "array[9]")
deferred_dataref("Strato/777/fuel/pump_fault", "array[9]")
deferred_dataref("Strato/777/fuel/sensor", "array[9]")
deferred_dataref("Strato/777/fuel/auto_stop", "array[2]")
deferred_dataref("Strato/777/fuel/inhibit", "array[2]")
deferred_dataref("Strato/777/fuel/valve_cmd", "array[10]")
deferred_dataref("Strato/777/fuel/valve_pos", "array[10]")
deferred_dataref("Strato/777/fuel/valve_state", "array[10]")
deferred_dataref("Strato/777/fuel/valve_jam", "array[10]")
deferred_dataref("Strato/777/fuel/valve_invalid", "array[10]")
deferred_dataref("Strato/777/fuel/valve_light", "array[6]")
deferred_dataref("Strato/777/fuel/fire_handle", "array[2]")
deferred_dataref("Strato/777/fuel/source", "array[2]")
deferred_dataref("Strato/777/fuel/suction", "array[2]")
deferred_dataref("Strato/777/fuel/apu_source", "number")
deferred_dataref("Strato/777/fuel/scavenge", "array[2]")
deferred_dataref("Strato/777/fuel/scavenge_fault", "array[2]")
deferred_dataref("Strato/777/fuel/scavenge_alert", "number")
deferred_dataref("Strato/777/fuel/imbalance", "number")
deferred_dataref("Strato/777/fuel/pointer", "number")
deferred_dataref("Strato/777/fuel/balanced", "number")
deferred_dataref("Strato/777/fuel/low_main", "array[2]")
deferred_dataref("Strato/777/fuel/in_center", "number")
deferred_dataref("Strato/777/fuel/low_center", "number")
deferred_dataref("Strato/777/fuel/armed", "number")
deferred_dataref("Strato/777/fuel/manual", "number")
deferred_dataref("Strato/777/fuel/remain", "number")
deferred_dataref("Strato/777/fuel/minutes", "number")
deferred_dataref("Strato/777/fuel/rate", "number")
deferred_dataref("Strato/777/fuel/dump_rate", "array[3]")
deferred_dataref("Strato/777/fuel/nozzle_rate", "array[2]")
deferred_dataref("Strato/777/fuel/hold_seconds", "number")
deferred_dataref("Strato/777/fuel/completed", "number")
deferred_dataref("Strato/777/fuel/auto_fault", "number")
deferred_dataref("Strato/777/fuel/sys_fault", "number")
deferred_dataref("Strato/777/fuel/main_fault", "number")
deferred_dataref("Strato/777/fuel/arm_light", "number")
deferred_dataref("Strato/777/fuel/control_fail", "number")
deferred_dataref("Strato/777/fuel/stop_fail", "number")
deferred_dataref("Strato/777/fuel/refuel_door", "number")
deferred_dataref("Strato/777/fuel/burn_kg", "number")
deferred_dataref("Strato/777/fuel/dumped_kg", "number")
deferred_command("Strato/777/fuel/pull","Pull fuel to remain selector")
deferred_command("Strato/777/fuel/push","Push fuel to remain selector")
deferred_command("Strato/777/fuel/toggle","Select MAN or MLW")
deferred_command("Strato/777/fuel/decr","Decrease fuel to remain")
deferred_command("Strato/777/fuel/incr","Increase fuel to remain")
deferred_command("Strato/777/fuel/fast_decr","Fast decrease fuel to remain")
deferred_command("Strato/777/fuel/fast_incr","Fast increase fuel to remain")

-- Versioned discrete requests and replies for NextGenSystems.
deferred_dataref("Strato/777/native/v1/fuel_in", "array[13]")
deferred_dataref("Strato/777/native/v1/fuel_out", "array[13]")
