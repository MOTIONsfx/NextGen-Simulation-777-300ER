--[[
*****************************************************************************************
* Script Name: Air
* Author Name: remenkemi
* Script Description: Init script for pneumatics
*****************************************************************************************
--]]

--replace create_command
function deferred_command(name,desc,nilFunc)
	c = XLuaCreateCommand(name,desc)
	--print("Deferred command: "..name)
	--XLuaReplaceCommand(c,null_command)
	return nil --make_command_obj(c)
end

--replace create_dataref
function deferred_dataref(name,type,notifier)
	--print("Deferred dataref: "..name)
	dref=XLuaCreateDataRef(name, type,"yes",notifier)
	return wrap_dref_any(dref,type)
end

--*************************************************************************************--
--**                             CREATE CUSTOM COMMANDS                              **--
--*************************************************************************************--


--*************************************************************************************--
--**                             CREATE CUSTOM DATAREFS                              **--
--*************************************************************************************--

B777DR_bleed_valves_status = deferred_dataref("Strato/777/air/bleed_valves_status", "array[3]") -- eng 1, 2, apu
-- ^ these are for the synopticm 1 for open and 2 for flow. off vs auto will just be vars (switch pos animated off of)

--hyd

--B777DR_synoptic_flow = deferred_dataref("Strato/777/air/synoptic_flow", "number[21]")
--B777DR_synoptic_open = deferred_dataref("Strato/777/air/synoptic_open", "number[12]")


-- Anti Ice
B777DR_engine_anti_ice_valves_status = deferred_dataref("Strato/777/air/engine_anti_ice_valves_status", "array[2]") -- L, R; Is this necessary?
B777DR_wing_anti_ice_valves_status = deferred_dataref("Strato/777/air/wing_anti_ice_valves_status", "array[2]") -- L, R; is this necessary?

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


B777DR_air_hyd_pump_state = find_dataref("Strato/777/hydraulics/pump/primary/actual")

-- B777DR_landing_alt_man = deferred_dataref("Strato/777/air/landing_alt_man", "number") -- 0 = auto, 1 = manual -- switch will be command, go up to 500 after certain duration
-- B777DR_outflow_valve_auto_sw = deferred_dataref("Strato/777/air/outflow_valve_auto", "array[2]")
-- B777CMD_outflow_valve_open_fwd = deferred_command("Strato/777/air/outflow_fwd_open", "Forward Outflow Valve Open (Manual Mode)", outflow_fwd_open_CMDhandler)
-- B777CMD_outflow_valve_close_fwd = deferred_command("Strato/777/air/outflow_fwd_close", "Forward Outflow Valve Close (Manual Mode)", outflow_fwd_close_CMDhandler)
-- B777CMD_outflow_valve_open_aft = deferred_command("Strato/777/air/outflow_aft_open", "Aft Outflow Valve Open (Manual Mode)", outflow_aft_open_CMDhandler)
-- B777CMD_outflow_valve_close_aft = deferred_command("Strato/777/air/outflow_aft_close", "Aft Outflow Valve Close (Manual Mode)", outflow_aft_close_CMDhandler)
-- B777CMD_landing_alt_up = deferred_command("Strato/777/air/landing_alt_up", "Landing Altitude Up")
-- B777CMD_landing_alt_dn = deferred_command("Strato/777/air/landing_alt_dn", "Landing Altitude Down")
-- B777CMD_btn_engL = deferred_command("Strato/777/air/eng_L_sw", "Left Engine Bleed Switch")
-- B777CMD_btn_apu = deferred_command("Strato/777/air/apu_sw", "APU Bleed Switch")
-- B777CMD_btn_engR = deferred_command("Strato/777/air/eng_R_sw", "Right Engine Bleed Switch")


B777DR_iso_valves_sw_pos = deferred_dataref("Strato/777/air/isolation_valves_sw_pos", "array[3]") -- L, C, R
DR_iso_vlv_stat = deferred_dataref("Strato/777/air/isolation_valves_status", "array[3]") -- L, C, R


B777CMD_btn_isoL = deferred_command("Strato/777/air/isln_L_sw", "Left Isolation Valve Switch", B777_isoL_cmdHandler)
B777CMD_btn_isoC = deferred_command("Strato/777/air/isln_C_sw", "Center Isolation Valve Switch", B777_isoC_cmdHandler)
B777CMD_btn_isoR = deferred_command("Strato/777/air/isln_R_sw", "Right Isolation Valve Switch", B777_isoR_cmdHandler)

B777CMD_btn_packL = deferred_command("Strato/777/air/pack_L_sw", "Left Pack Valve Switch", function(p,d)packL:switchListener(p)end)
B777CMD_btn_packR = deferred_command("Strato/777/air/pack_R_sw", "Right Pack Valve Switch", function(p,d)packR:switchListener(p)end)
B777CMD_btn_trimL = deferred_command("Strato/777/air/trim_L_sw", "Left Trim Valve Switch", function(p,d)trimL:switchListener(p)end)
B777CMD_btn_trimR = deferred_command("Strato/777/air/trim_R_sw", "Right Trim Valve Switch", function(p,d)trimR:switchListener(p)end)
deferred_dataref("Strato/777/air/bleed_valves_sw_pos", "array[3]")
deferred_dataref("Strato/777/air/duct_demand", "array[2]")
deferred_dataref("Strato/777/air/cruise_ft", "number")
deferred_dataref("Strato/777/air/destination_ft", "number")
deferred_dataref("Strato/777/air/destination_valid", "number")
deferred_dataref("Strato/777/air/landing_alt_man", "number")
deferred_dataref("Strato/777/air/landing_alt_missing", "number")
deferred_dataref("Strato/777/air/outflow_valve_auto", "array[2]")
deferred_dataref("Strato/777/air/cabin_mode", "number")
deferred_command("Strato/777/air/eng_L_sw", "777 eng L sw")
deferred_command("Strato/777/air/eng_R_sw", "777 eng R sw")
deferred_command("Strato/777/air/apu_sw", "777 apu sw")
deferred_command("Strato/777/air/landing_alt_man", "777 landing alt man")
deferred_command("Strato/777/air/landing_alt_up", "777 landing alt up")
deferred_command("Strato/777/air/landing_alt_dn", "777 landing alt dn")
deferred_command("Strato/777/air/outflow_fwd_auto", "777 outflow fwd auto")
deferred_command("Strato/777/air/outflow_fwd_open", "777 outflow fwd open")
deferred_command("Strato/777/air/outflow_fwd_close", "777 outflow fwd close")
deferred_command("Strato/777/air/outflow_aft_auto", "777 outflow aft auto")
deferred_command("Strato/777/air/outflow_aft_open", "777 outflow aft open")
deferred_command("Strato/777/air/outflow_aft_close", "777 outflow aft close")

-- Passenger 300ER air supply, pack protection and AIR display.
deferred_dataref("Strato/777/air/isln_jam", "array[3]")
deferred_dataref("Strato/777/air/isln_failed", "array[3]")
deferred_dataref("Strato/777/air/isln_closed_light", "array[3]")
deferred_dataref("Strato/777/air/bleed_failed", "array[3]")
deferred_dataref("Strato/777/air/bleed_off_light", "array[3]")
deferred_dataref("Strato/777/air/bleed_alert", "array[3]")
deferred_dataref("Strato/777/air/leak", "array[5]")
deferred_dataref("Strato/777/air/loss", "array[5]")
deferred_dataref("Strato/777/air/pack_trip", "array[2]")
deferred_dataref("Strato/777/air/pack_fault", "array[2]")
deferred_dataref("Strato/777/air/pack_acm_failed", "array[2]")
deferred_dataref("Strato/777/air/pack_standby", "array[2]")
deferred_dataref("Strato/777/air/pack_off_light", "array[2]")
deferred_dataref("Strato/777/air/trim_trip", "array[2]")
deferred_dataref("Strato/777/air/trim_fault", "array[2]")
deferred_dataref("Strato/777/air/trim_fault_light", "array[2]")
deferred_dataref("Strato/777/air/duct_invalid", "array[2]")
deferred_dataref("Strato/777/air/hyd_duct_press", "array[2]")
deferred_dataref("Strato/777/air/temp_selector", "array[2]")
deferred_dataref("Strato/777/air/zone_offset", "array[6]")
deferred_dataref("Strato/777/air/cargo_high", "array[2]")
deferred_dataref("Strato/777/air/zone_invalid", "array[9]")
deferred_dataref("Strato/777/air/segment", "array[4]")
deferred_dataref("Strato/777/air/isln_flow", "array[3]")
deferred_dataref("Strato/777/air/pack_invalid", "array[2]")
deferred_dataref("Strato/777/air/ready", "number")
deferred_dataref("Strato/777/air/apu_running", "number")
deferred_dataref("Strato/777/air/ground_air", "number")
deferred_dataref("Strato/777/air/start_hold", "number")
deferred_dataref("Strato/777/air/apu_fire", "number")
deferred_dataref("Strato/777/air/fd_trim", "number")
deferred_dataref("Strato/777/air/airflow_inhibit", "number")
deferred_command("Strato/777/air/cond_reset", "777 air cond reset")
deferred_command("Strato/777/air/maintenance_reset", "777 air maintenance reset")
deferred_command("Strato/777/air/deck_cool", "777 air deck cool")
deferred_command("Strato/777/air/deck_warm", "777 air deck warm")
deferred_command("Strato/777/air/cabin_cool", "777 air cabin cool")
deferred_command("Strato/777/air/cabin_warm", "777 air cabin warm")
deferred_command("Strato/777/air/aft_high", "777 air aft high")
deferred_command("Strato/777/air/bulk_high", "777 air bulk high")
deferred_dataref("Strato/777/native/v2/air_in", "array[13]")
deferred_dataref("Strato/777/native/v2/air_out", "array[13]")

-- Pack scheduling, APU-to-pack takeoff and overhead feedback.
deferred_dataref("Strato/777/air/upper_failed", "array[2]")
deferred_dataref("Strato/777/air/lower_failed", "array[2]")
deferred_dataref("Strato/777/air/ctc_backup", "array[2]")
deferred_dataref("Strato/777/air/cargo_fire", "array[2]")
deferred_dataref("Strato/777/air/flow_lbm", "array[2]")
deferred_dataref("Strato/777/air/flow_target", "array[2]")
deferred_dataref("Strato/777/air/upper_flow", "array[2]")
deferred_dataref("Strato/777/air/lower_flow", "array[2]")
deferred_dataref("Strato/777/air/schedule", "array[2]")
deferred_dataref("Strato/777/air/apu_demand", "array[2]")
deferred_dataref("Strato/777/air/recirc_select", "array[2]")
deferred_dataref("Strato/777/air/fan_failed", "array[4]")
deferred_dataref("Strato/777/air/fan_trip", "array[4]")
deferred_dataref("Strato/777/air/outlet_c", "array[2]")
deferred_dataref("Strato/777/air/compressor_c", "array[2]")
deferred_dataref("Strato/777/air/temp_invalid", "array[2]")
deferred_dataref("Strato/777/air/overheat_latch", "array[2]")
deferred_dataref("Strato/777/air/backup_full_open", "array[2]")
deferred_dataref("Strato/777/air/apu_entry", "number")
deferred_dataref("Strato/777/air/apu_state", "number")
deferred_dataref("Strato/777/air/apu_wait", "number")
deferred_dataref("Strato/777/air/takeoff_elapsed", "number")
deferred_dataref("Strato/777/air/preflight_test", "number")
deferred_dataref("Strato/777/air/reset_pressed", "number")
deferred_command("Strato/777/air/recirc_upper", "777 upper recirculation fans")
deferred_command("Strato/777/air/recirc_lower", "777 lower recirculation fans")

-- ATA 21-31. All two-element arrays are forward, aft.
deferred_dataref("Strato/777/air/press/min_rate", "number")
deferred_dataref("Strato/777/air/press/external", "number")
deferred_dataref("Strato/777/air/press/leak", "number")
deferred_dataref("Strato/777/air/press/port_fault", "number")
deferred_dataref("Strato/777/air/press/climb_sec", "number")
deferred_dataref("Strato/777/air/press/descent_sec", "number")
deferred_dataref("Strato/777/air/press/tod", "number")
deferred_dataref("Strato/777/air/press/ldg_turn", "number")
deferred_dataref("Strato/777/air/press/phase", "number")
deferred_dataref("Strato/777/air/press/schedule", "number")
deferred_dataref("Strato/777/air/press/rate_limit", "number")
deferred_dataref("Strato/777/air/press/control", "number")
deferred_dataref("Strato/777/air/press/auto_fail", "number")
deferred_dataref("Strato/777/air/press/positive", "number")
deferred_dataref("Strato/777/air/press/negative", "number")
deferred_dataref("Strato/777/air/press/limiter", "number")
deferred_dataref("Strato/777/air/press/cabin_ft", "number")
deferred_dataref("Strato/777/air/press/cabin_fpm", "number")
deferred_dataref("Strato/777/air/press/delta", "number")
deferred_dataref("Strato/777/air/press/cab_color", "number")
deferred_dataref("Strato/777/air/press/dp_color", "number")
deferred_dataref("Strato/777/air/press/visible", "number")
deferred_dataref("Strato/777/air/press/landing_valid", "number")
deferred_dataref("Strato/777/air/press/warning", "number")
deferred_dataref("Strato/777/air/press/preflight", "number")
deferred_dataref("Strato/777/air/press/channel_fail", "array[4]")
deferred_dataref("Strato/777/air/press/motor_fail", "array[2]")
deferred_dataref("Strato/777/air/press/jam", "array[2]")
deferred_dataref("Strato/777/air/press/legacy_motor", "array[2]")
deferred_dataref("Strato/777/air/press/drive", "array[2]")
deferred_dataref("Strato/777/air/press/man_light", "array[2]")
deferred_dataref("Strato/777/air/press/command", "array[2]")
deferred_dataref("Strato/777/air/press/authority", "array[2]")
deferred_dataref("Strato/777/air/press/advisory", "array[2]")
deferred_dataref("Strato/777/air/press/outflow", "array[2]")
deferred_dataref("Strato/777/native/v1/press_in", "array[8]")
deferred_dataref("Strato/777/native/v1/press_out", "array[8]")
deferred_command("Strato/777/air/landing_alt_up_fast", "777 landing altitude up 500 ft")
deferred_command("Strato/777/air/landing_alt_dn_fast", "777 landing altitude dn 500 ft")

-- ATA 30. Selector order WING / L / R. Window order L SIDE / L FWD / R FWD / R SIDE.
deferred_dataref("Strato/777/air/ice/engine_ice", "number")
deferred_dataref("Strato/777/air/ice/wing_ice", "number")
deferred_dataref("Strato/777/air/ice/engine_caution", "number")
deferred_dataref("Strato/777/air/ice/wing_advisory", "number")
deferred_dataref("Strato/777/air/ice/hot_advisory", "number")
deferred_dataref("Strato/777/air/ice/takeoff_inhibit", "number")
deferred_dataref("Strato/777/air/ice/inhibited", "number")
deferred_dataref("Strato/777/air/ice/wing_command", "number")
deferred_dataref("Strato/777/air/ice/wing_fault", "number")
deferred_dataref("Strato/777/air/ice/flight_seconds", "number")
deferred_dataref("Strato/777/air/ice/tat_heat", "number")
deferred_dataref("Strato/777/air/ice/tat_fail", "number")
deferred_dataref("Strato/777/air/ice/bleed_c", "number")
deferred_dataref("Strato/777/air/ice/autoslat", "number")
deferred_dataref("Strato/777/air/ice/wing_hold", "number")
deferred_dataref("Strato/777/air/ice/detector_fail", "array[2]")
deferred_dataref("Strato/777/air/ice/detector_stuck", "array[2]")
deferred_dataref("Strato/777/air/ice/detector_bad", "array[2]")
deferred_dataref("Strato/777/air/ice/cycles", "array[2]")
deferred_dataref("Strato/777/air/ice/frequency", "array[2]")
deferred_dataref("Strato/777/air/ice/heater_seconds", "array[2]")
deferred_dataref("Strato/777/air/ice/sensor_override", "array[2]")
deferred_dataref("Strato/777/air/ice/eai_fault", "array[2]")
deferred_dataref("Strato/777/air/ice/eai_leak", "array[2]")
deferred_dataref("Strato/777/air/ice/eai_loss", "array[2]")
deferred_dataref("Strato/777/air/ice/eai_low", "array[2]")
deferred_dataref("Strato/777/air/ice/eai_command", "array[2]")
deferred_dataref("Strato/777/air/ice/eai_disagree", "array[2]")
deferred_dataref("Strato/777/air/ice/approach_idle", "array[2]")
deferred_dataref("Strato/777/air/ice/full_open", "array[2]")
deferred_dataref("Strato/777/air/ice/wai_fault", "array[2]")
deferred_dataref("Strato/777/air/ice/wai_disagree", "array[2]")
deferred_dataref("Strato/777/air/ice/whcu_fail", "array[2]")
deferred_dataref("Strato/777/air/ice/backup_fail", "array[2]")
deferred_dataref("Strato/777/air/ice/backup_switch", "array[2]")
deferred_dataref("Strato/777/air/ice/backup", "array[2]")
deferred_dataref("Strato/777/air/ice/aoa_fail", "array[2]")
deferred_dataref("Strato/777/air/ice/aoa_heat", "array[2]")
deferred_dataref("Strato/777/air/ice/wiper_select", "array[2]")
deferred_dataref("Strato/777/air/ice/wiper_fail", "array[2]")
deferred_dataref("Strato/777/air/ice/wiper_mode", "array[2]")
deferred_dataref("Strato/777/air/ice/wiper_cycles", "array[2]")
deferred_dataref("Strato/777/air/ice/wiper_angle", "array[2]")
deferred_dataref("Strato/777/air/ice/selector", "array[3]")
deferred_dataref("Strato/777/air/ice/pitot_fail", "array[3]")
deferred_dataref("Strato/777/air/ice/pitot_heat", "array[3]")
deferred_dataref("Strato/777/air/ice/window_select", "array[4]")
deferred_dataref("Strato/777/air/ice/window_fail", "array[4]")
deferred_dataref("Strato/777/air/ice/window_hot", "array[4]")
deferred_dataref("Strato/777/air/ice/window_inop", "array[4]")
deferred_dataref("Strato/777/air/ice/window_light", "array[4]")
deferred_dataref("Strato/777/air/ice/window_enabled", "array[4]")
deferred_dataref("Strato/777/air/ice/window_power", "array[4]")
deferred_dataref("Strato/777/air/ice/sensor_fail", "array[4]")
deferred_dataref("Strato/777/air/ice/pane_c", "array[6]")
deferred_dataref("Strato/777/air/ice/pane_power", "array[6]")
deferred_dataref("Strato/777/native/v1/ice_in", "array[13]")
deferred_dataref("Strato/777/native/v1/ice_out", "array[13]")
deferred_command("Strato/777/air/ice/wing_dec", "777 wing anti-ice dec")
deferred_command("Strato/777/air/ice/wing_inc", "777 wing anti-ice inc")
deferred_command("Strato/777/air/ice/engine_l_dec", "777 engine l anti-ice dec")
deferred_command("Strato/777/air/ice/engine_l_inc", "777 engine l anti-ice inc")
deferred_command("Strato/777/air/ice/engine_r_dec", "777 engine r anti-ice dec")
deferred_command("Strato/777/air/ice/engine_r_inc", "777 engine r anti-ice inc")
deferred_command("Strato/777/air/ice/window_l_side", "777 window heat l side")
deferred_command("Strato/777/air/ice/window_l_fwd", "777 window heat l fwd")
deferred_command("Strato/777/air/ice/window_r_fwd", "777 window heat r fwd")
deferred_command("Strato/777/air/ice/window_r_side", "777 window heat r side")

deferred_dataref("Strato/777/air/ice/pitot_demand","number")
