--[[
*****************************************************************************************
* Script Name: gear
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for landing gear and brakes
*****************************************************************************************
--]]

include("constants.lua")
include("misc_tools.lua")

--X plane datarefs
--Cockpit controls
throttle_pos = globalPropertyf("sim/cockpit2/engine/actuators/throttle_ratio_all")
rudder_pedals = globalPropertyf("Strato/777/cockpit/switches/rud_pedals")
--gear_handle = globalPropertyi("sim/cockpit2/controls/gear_handle_down")
--Indicators
ra_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
ra_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_copilot")
--Brakes
Xplane_park_brake = globalPropertyf("sim/flightmodel/controls/parkbrake")
R_wheel_brake = globalPropertyf("sim/cockpit2/controls/right_brake_ratio")
toe_brakes_R = globalPropertyfae("sim/joystick/joy_mapped_axis_value", 8)
L_wheel_brake = globalPropertyf("sim/cockpit2/controls/left_brake_ratio")
toe_brakes_L = globalPropertyfae("sim/joystick/joy_mapped_axis_value", 7)
--Speeds, temperatures, etc
oat = globalPropertyf("sim/cockpit2/temperature/outside_air_temp_degc")
ground_speed = globalPropertyf("sim/flightmodel/position/groundspeed")
tas = globalPropertyf("sim/flightmodel/position/true_airspeed")
--Gear tire speeds
nw_speed = globalPropertyfae("sim/flightmodel2/gear/tire_rotation_speed_rad_sec", 1)
rmw_speed = globalPropertyfae("sim/flightmodel2/gear/tire_rotation_speed_rad_sec", 2)
lmw_speed = globalPropertyfae("sim/flightmodel2/gear/tire_rotation_speed_rad_sec", 3)
--Gear positions
nw_actual = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", 1)
mlg_actual_R = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", 2)
mlg_actual_L = globalPropertyfae("sim/aircraft/parts/acf_gear_deploy", 3)
--Eagle claw
--custom_eag_claw = createGlobalPropertyfa("Strato/777/custom_eagle_claw", {0, 0, 0})
sim_eag_R = globalPropertyfae("sim/flightmodel2/gear/eagle_claw_angle_deg", 2)
custom_eag_R = globalPropertyfae("Strato/777/custom_eagle_claw", 2)
sim_eag_L = globalPropertyfae("sim/flightmodel2/gear/eagle_claw_angle_deg", 3)
custom_eag_L = globalPropertyfae("Strato/777/custom_eagle_claw", 3)
--Tire skid speeds, failures
tire_skid_speed_L = globalPropertyfae("sim/flightmodel2/gear/tire_skid_speed_mtr_sec", 2)
L_tire_fail = globalPropertyi("sim/operation/failures/rel_tire3")
tire_skid_speed_R = globalPropertyfae("sim/flightmodel2/gear/tire_skid_speed_mtr_sec", 3)
R_tire_fail = globalPropertyi("sim/operation/failures/rel_tire2")
--Steering
nw_strg = globalPropertyfae("sim/flightmodel/parts/tire_steer_cmd", 1)
r_w_strg = globalPropertyfae("sim/flightmodel/parts/tire_steer_cmd", 2)
l_w_strg = globalPropertyfae("sim/flightmodel/parts/tire_steer_cmd", 3)
--Ground collision
nw_onground = globalPropertyiae("sim/flightmodel2/gear/on_ground", 1)
rmw_onground = globalPropertyiae("sim/flightmodel2/gear/on_ground", 2)
lmw_onground = globalPropertyiae("sim/flightmodel2/gear/on_ground", 3)
on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")
--Position
t_phi = globalPropertyf("sim/flightmodel/position/true_phi") --bank angle
t_theta = globalPropertyf("sim/flightmodel/position/true_theta") --pitch
--Flight controls
rudder = globalPropertyfae("sim/flightmodel2/wing/rudder1_deg", 1)
--Operation
f_time = globalPropertyf("sim/operation/misc/frame_rate_period")
gear_ovrd = globalPropertyi("sim/operation/failures/rel_gear_act")
--Own datarefs
brake_sys = globalPropertyi("Strato/777/gear/shuttle_valve") --position of the brake shuttle valve
brake_qty_L = globalPropertyf("Strato/777/gear/qty_brake_L") --overall fluid quantity in left brakes
brake_qty_R = globalPropertyf("Strato/777/gear/qty_brake_R") --overall fluid quantity in left brakes
sys_C_press = globalPropertyiae("Strato/777/hydraulics/press", 2)
sys_R_press = globalPropertyiae("Strato/777/hydraulics/press", 3)
c_time = globalPropertyf("Strato/777/time/current")
gear_load = globalPropertyfae("Strato/777/hydraulics/load", 9)
altn_gear = globalPropertyi("Strato/777/gear/altn_extnsn")
gear_lever = globalPropertyi("Strato/777/cockpit/switches/gear_tgt")
normal_gear = globalPropertyi("sim/cockpit2/controls/gear_handle_down")
act_press = globalPropertyi("Strato/777/gear/actuator_press")
kill_gear = globalPropertyi("Strato/777/kill_gear")

handle_pos = createGlobalPropertyf("Strato/777/gear/norm_extnsn", 0)
lock_ovrd = createGlobalPropertyi("Strato/777/gear/lock_ovrd", 0)
realistic_prk_brk = createGlobalPropertyi("Strato/777/gear/park_brake_realistic", 1)
main_s_locked = createGlobalPropertyi("Strato/777/gear/main_s_locked", 1)
brake_press_L = createGlobalPropertyi("Strato/777/gear/brake_press_L", 0)
truck_L_brake_temp = createGlobalPropertyfa("Strato/777/gear/truck_L_temp", {0, 0, 0})
truck_L_max = createGlobalPropertyf("Strato/777/gear/truck_L_max", 0)
truck_L_psi = createGlobalPropertyfa("Strato/777/gear/truck_L_psi", {0, 0, 0, 0, 0, 0}) --psi for each pair of tires
brake_press_R = createGlobalPropertyi("Strato/777/gear/brake_press_R", 0)
truck_R_brake_temp = createGlobalPropertyfa("Strato/777/gear/truck_R_temp", {0, 0, 0})
truck_R_max = createGlobalPropertyf("Strato/777/gear/truck_R_max", 0)
truck_R_psi = createGlobalPropertyfa("Strato/777/gear/truck_R_psi", {0, 0, 0, 0, 0, 0}) --psi for each pair of tires
park_brake_valve = createGlobalPropertyi("Strato/777/gear/park_brake_valve", 0)
man_keyboard = createGlobalPropertyi("Strato/777/gear/man_keyboard", 0) --1 if user is braking using keyboard
brake_acc = createGlobalPropertyf("Strato/777/gear/brake_acc", 3000)
acc_press_tgt = createGlobalPropertyf("Strato/777/gear/brake_acc_tgt", 3000)
brake_acc_in_use = createGlobalPropertyi("Strato/777/gear/brake_acc_in_use", 0)
doors = createGlobalPropertyfa("Strato/777/gear/doors", {1, 0, 0, 0})
brake_load = createGlobalPropertyfa("Strato/777/gear/brake_load", {0, 0})
acc_load_current = createGlobalPropertyf("Strato/777/gear/acc_load_current", 0)
acc_load_past = createGlobalPropertyf("Strato/777/gear/acc_load_past", 0)
eicas_brake_temp = createGlobalPropertyi("Strato/777/eicas/brake_temp", 0)
eicas_tire_press = createGlobalPropertyi("Strato/777/eicas/tire_press", 0)
man_brakes_L = globalPropertyf("Strato/777/gear/manual_braking_L")
man_brakes_R = globalPropertyf("Strato/777/gear/manual_braking_R")

autobrk_mode = globalPropertyi("Strato/777/gear/autobrake_mode")
autobrk_act = globalPropertyf("Strato/777/gear/autobrk_cmd")
autobrk_apply = globalPropertyi("Strato/777/gear/autobrk_apply")


mlg_door_tgt = 0
nose_door_tgt = 0
nose_door_ready = false
mlg_door_ready = false
eag_claw_adjust = false
mlg_target = 1
nose_gear_target = 1
ldg_extend = 0
mlg_locked = 1
nose_gear_locked = 1
altn_used = 0
actuator_press = {0, 0}

eag_claw_sync = 1
eag_claw_target = {0, 0}

pressures_L = {203, 210, 219, 204, 200, 216}
L_fuse_plugs_melt = {0, 0, 0}
pressures_R = {213, 204, 215, 201, 205, 219}
R_fuse_plugs_melt = {0, 0, 0}
L_brake_tgt = 0
R_brake_tgt = 0
tmp = {0, 0} --time when we just started using brakes
tmp_ovht_L = {0, 0, 0}
tmp_ovht_R = {0, 0, 0}
on_time = {0, 0} --brake on time
truck_brake_temp_L = {0, 0, 0}
truck_brake_temp_R = {0, 0, 0}
TBRS_active_L = 1 --Taxi brake release system target brake index
TBRS_active_R = 1
TBRS_landing_decel = false
gs_past = 0
brake_L_temp = 0
L_brake_past = 0
brake_R_temp = 0
R_brake_past = 0
temp_v = 0

-- AMM 29-10-00-025. The isolated C1 outlet is dedicated to
-- alternate brakes and, after release of its own valve, the nose gear.
local valveClosed=globalPropertyia("Strato/777/hydraulics/valve/closed")
local alternatePressure=globalPropertyi("Strato/777/hydraulics/alternate_pressure")
local function brakeSupply()
    if get(valveClosed,3)==1 then return get(alternatePressure) end
    return get(sys_C_press)
end
local function noseSupply()
    if get(valveClosed,4)==1 then return 0 end
    return brakeSupply()
end
function UpdateShuttleValve()
	if brakeSupply() > 200 or get(sys_R_press) > 200 then
		if brakeSupply() > 200 then
			if get(sys_R_press) > 200 then
				set(brake_sys, 3)
			else
				set(brake_sys, 2)
			end
		else
			set(brake_sys, 3)
		end
	end
end

function UpdateManualBraking()
	if get(man_keyboard) == 0 then --if user is not using keyboard shortcuts to brake, update brakes using values from toe brakes
		set(man_brakes_L, get(toe_brakes_L))
		set(man_brakes_R, get(toe_brakes_R))
	end
end

function UpdateBrakeOnTime()
	if get(L_wheel_brake) > 0 then
		on_time[1] = get(c_time) - tmp[1]
	end
	if get(R_wheel_brake) > 0 then
		on_time[2] = get(c_time) - tmp[2]
	end
end

local released={1,1}
local pressed={false,false}
function UpdateTruckBrakes()
    local speed=get(ground_speed)*1.943844
    local left,right=get(man_brakes_L),get(man_brakes_R)
    if get(autobrk_apply)==1 or speed>=45 and math.max(left,right)>.01 then TBRS_landing_decel=true
    elseif speed<45 and math.max(left,right)<.01 then TBRS_landing_decel=false end
    local taxi=get(park_brake_valve)==0 and get(sys_R_press)>200 and speed>0 and speed<45
        and not TBRS_landing_decel and math.max(left,right)<.7
    local function axle(side,demand)
        if not taxi then pressed[side]=false; return 4 end
        if demand>.01 then pressed[side]=true
        elseif pressed[side] then released[side]=released[side]%3+1; pressed[side]=false end
        return released[side]
    end
    TBRS_active_L,TBRS_active_R=axle(1,left),axle(2,right)
end

function UpdateBrakeTemperatures(delay)
	if get(c_time) >= temp_v + delay then
		--initial formula was BDTm = (0.527 * q * Sqrt (t)) / Sqrt(p*c*k) + Tamb where 
		--q is the heat flux (watts/m^2)
		--p is the density of the brake disc (kg/m^3)
		--c is the brake disc specific heat capacity (J/kg/K)
		--k is the brake disc thermal conductivity (W/(m*K))
		--However, I modified it so that it reflects change in heat generated when there is more friction and cooling
		local L_cooler = bool2num(-1 == GetWindVector()) --defines if this side has more airflow
		local L_deployed = bool2num(1 == get(mlg_actual_L))
		local R_cooler  = bool2num(1 == GetWindVector())
		local R_deployed = bool2num(1 == get(mlg_actual_R))
		--Calculating gain in temperature because of braking here
		local p1 = 0
		if get(tas) > 0 then
			p1 = 0.527 * 10000 * get(ground_speed) * (get(ground_speed) / get(tas)) * get(on_ground)
		end
		local p2 = math.sqrt(1450 * 2020 * 5.28)
		local L_temp_no_askid = 0
		local R_temp_no_askid = 0
		if get(brake_acc_in_use) == 1 then
			L_temp_no_askid = (p1 * math.sqrt(on_time[1]) * get(man_brakes_L) * 0.25) / p2
			R_temp_no_askid = (p1 * math.sqrt(on_time[2]) * get(man_brakes_R) * 0.25) / p2
		end
		local L_temp = (p1 * math.sqrt(on_time[1]) * get(L_wheel_brake) * 0.25) / p2
		local R_temp = (p1 * math.sqrt(on_time[2]) * get(R_wheel_brake) * 0.25) / p2
		--Cooling would be slower when parking brake is on
		local L_cooling_coeff = 0.008 + 0.002 * L_cooler
		local R_cooling_coeff = 0.008 + 0.002 * R_cooler
		--This is where all the cooling is simulated
		local cool_L = (get(oat) - brake_L_temp) * (1 - get(L_wheel_brake) * 0.4) * get(f_time) * L_cooling_coeff * (get(tas) - (get(oat) - brake_L_temp) * 0.002) * 0.2 * L_deployed
		local cool_R = (get(oat) - brake_R_temp) * (1 - get(R_wheel_brake) * 0.4) * get(f_time) * R_cooling_coeff * (get(tas) - (get(oat) - brake_R_temp) * 0.002) * 0.2 * R_deployed
		local L_tgt_temp = L_temp + cool_L 
		local R_tgt_temp = R_temp + cool_R
		brake_L_temp = brake_L_temp + L_tgt_temp
		brake_R_temp = brake_R_temp + R_tgt_temp
		--Update temperatures for each truck
		for i=1,3 do 
			if i ~= TBRS_active_L then
				if truck_brake_temp_L[i] <= 545 and truck_brake_temp_L[i] + L_tgt_temp > 545 then
					tmp_ovht_L[i] = get(c_time)
				end
				if get(brake_acc_in_use) == 0 or i < 3 then
					truck_brake_temp_L[i] = truck_brake_temp_L[i] + L_tgt_temp --If all of the weels can brake, make all temperatures rise
				else
					truck_brake_temp_L[i] = truck_brake_temp_L[i] + L_temp_no_askid + cool_L
				end
			else
				local L_wheel_temp = (get(oat) - truck_brake_temp_L[i]) * get(f_time) * L_cooling_coeff * get(tas) * 0.2 * L_deployed --cool the brakes that aren't working
				truck_brake_temp_L[i] = truck_brake_temp_L[i] + L_wheel_temp
			end
			if i ~= TBRS_active_R then
				if truck_brake_temp_R[i] <= 545 and truck_brake_temp_R[i] + R_tgt_temp > 545 then
					tmp_ovht_R[i] = get(c_time)
				end
				if get(brake_acc_in_use) == 0 or i < 3 then
					truck_brake_temp_R[i] = truck_brake_temp_R[i] + R_tgt_temp --If all of the weels can brake, make all temperatures rise
				else
					truck_brake_temp_R[i] = truck_brake_temp_R[i] + R_temp_no_askid + cool_R
				end
			else
				local R_wheel_temp = (get(oat) - truck_brake_temp_R[i]) * get(f_time) * R_cooling_coeff * get(tas) * 0.2 * R_deployed
				truck_brake_temp_R[i] = truck_brake_temp_R[i] + R_wheel_temp
			end
		end
		temp_v = get(c_time)
	end
end

-- Pair temperatures follow the source aircraft's six axle sensors.
-- Heat calibration and tire thresholds are simulator approximations.
local hot,hotSince={},{}
local nosePsi=createGlobalPropertyfa("Strato/777/gear/nose_psi",{202,200})
local tireAlert=createGlobalPropertyia("Strato/777/gear/tire_alert",{0,0,0,0,0,0,0,0,0,0,0,0,0,0})
local function inspect(p,q,index1,index2)
    local mismatch=math.abs(p-q)>25
    local a,b=mismatch or p<150 or p>250,mismatch or q<150 or q>250
    set(tireAlert,a and 1 or 0,index1)
    set(tireAlert,b and 1 or 0,index2)
    return a or b
end
function UpdateTirePsi()
    local anyHot=false
    local fault=inspect(get(nosePsi,1),get(nosePsi,2),13,14)
    local dt=math.max(0,math.min(.2,get(f_time)))
    local function side(temp,base,plug,psi,offset,simFail)
        local empty=0
        for i=1,3 do
            local heat=temp[i]
            local idx=offset+i
            local indication=math.floor((heat*.0101-.5051)*10+.5)/10
            if indication>=5 then hot[idx]=true elseif indication<4.5 then hot[idx]=false end
            if hot[idx] then anyHot=true end
            if heat>=545 then
                hotSince[idx]=(hotSince[idx] or 0)+dt
                if hotSince[idx]>=math.max(5,120-heat*120/1090) then plug[i]=1 end
            else hotSince[idx]=0 end
            for j=i,i+3,3 do
                local value
                if plug[i]==1 then
                    base[j]=base[j]*math.exp(-.60*dt)
                    value=base[j]
                else value=base[j]+(heat-get(oat))*.0036 end
                set(psi,math.max(0,math.min(400,value)),j)
                if value<10 then empty=empty+1 end
            end
            if inspect(get(psi,i),get(psi,i+3),idx,idx+3) then fault=true end
        end
        if empty==6 then set(simFail,6) end
    end
    side(truck_brake_temp_L,pressures_L,L_fuse_plugs_melt,truck_L_psi,0,L_tire_fail)
    side(truck_brake_temp_R,pressures_R,R_fuse_plugs_melt,truck_R_psi,6,R_tire_fail)
    set(eicas_tire_press,fault and 1 or 0)
    set(eicas_brake_temp,anyHot and 1 or 0)
end

function UpdateBrakeAcc()
	local use = 0 --use of brake accumulator
	if brakeSupply() < 200 and get(sys_R_press) < 200 then
		use = 1
		local delta = (get(acc_load_current) - get(acc_load_past)) / 2
		local discharge = 400 * delta 
		if delta > 0 and get(acc_press_tgt) - discharge >= 0 then
			set(acc_press_tgt, get(acc_press_tgt) - discharge)
		end
		set(acc_load_past, get(acc_load_current))
	elseif get(sys_R_press) > get(brake_acc) then --brke accumulator charging
		set(acc_press_tgt, get(sys_R_press))
	end
	if math.abs(get(acc_press_tgt) - get(brake_acc)) < 1 and math.abs(get(acc_press_tgt) - get(brake_acc)) > 0 then --updating current accumulator pressure
		set(brake_acc, get(acc_press_tgt))
	elseif math.abs(get(acc_press_tgt) - get(brake_acc)) > 1 then
		set(brake_acc, get(brake_acc) + (get(acc_press_tgt) - get(brake_acc)) * 0.8 * get(f_time))
	end
	set(brake_acc_in_use, use)
end

function ApplyBrakingWithAntiSkid(tgt_L, tgt_R)
	local effect_L = 1
	local load_total = 0
	local supplyPsi=get(brake_sys)==2 and brakeSupply() or get(sys_R_press)
    if get(brake_acc_in_use)==1 then supplyPsi=get(brake_acc) end
    supplyPsi=math.max(0,math.min(3100,supplyPsi))
    if supplyPsi < 1500 then
		effect_L = supplyPsi / 1500
	end
	local effect_R = effect_L
	if TBRS_active_L ~= 4 then
		effect_L = effect_L * (2/3)
	end
	local skid_ratio_L = 0 --Custom skid ratio. Xplane's are sus
	if get(ground_speed) > 0 then
		skid_ratio_L = get(tire_skid_speed_L) / get(ground_speed)
	end
	if skid_ratio_L * 2 * bool2num(skid_ratio_L > 0.15) < tgt_L then --We don't want to apply negative braking, so check if we exceed the limit
		local tgt = tgt_L - skid_ratio_L * 2 * bool2num(skid_ratio_L > 0.15)
		if effect_L * tgt > 0 and get(L_wheel_brake) == 0 then --Update time when we started using the brake
			tmp[1] = get(c_time)
		end
		set(brake_press_L, get(brake_press_L) + (effect_L * tgt * supplyPsi - get(brake_press_L)) * 0.1)
		if get(brake_acc_in_use) == 0 then --set load to pedal setting when accumulator is in use to get more realistic consumption
			load_total = tgt
		end
	else
		set(brake_press_L, get(brake_press_L) + (get(park_brake_valve) * get(brake_press_L) - get(brake_press_L)) * 0.1)
	end
	set(L_wheel_brake, get(brake_press_L) / 3100)
	set(brake_qty_L, get(brake_qty_L) + (0.02 * get(brake_press_L) / 3100 - get(brake_qty_L)) * math.abs((get(brake_press_L) - supplyPsi) * 0.1 / 3100))
	if TBRS_active_R ~= 4 then
		effect_R = effect_R * (2/3)
	end
	local skid_ratio_R = 0
	if get(ground_speed) > 0 then
		skid_ratio_R = get(tire_skid_speed_R) / get(ground_speed)
	end
	if skid_ratio_R * 2 * bool2num(skid_ratio_R > 0.15) < tgt_R then
		local tgt = tgt_R - skid_ratio_R * 2 * bool2num(skid_ratio_R > 0.15) -- changed tgt_L to tgt_R - remenkemi
		if effect_R * tgt > 0 and get(R_wheel_brake) == 0 then
			tmp[2] = get(c_time)
		end
		set(brake_press_R, get(brake_press_R) + (effect_R * tgt * supplyPsi - get(brake_press_R)) * 0.1)
		if get(brake_acc_in_use) == 0 then
			load_total = load_total + tgt
		end
	else
		set(brake_press_R, get(brake_press_R) + (get(park_brake_valve) * get(brake_press_R) - get(brake_press_R)) * 0.1)
	end
	set(R_wheel_brake, get(brake_press_R) / 3100)
	set(brake_qty_R, get(brake_qty_R) + (0.02 * get(brake_press_R) / 3100 - get(brake_qty_R)) * math.abs((get(brake_press_R) - supplyPsi) * 0.1 / 3100))
	if get(brake_acc_in_use) == 1 then
		load_total = tgt_L + tgt_R
	end
	if get(sys_R_press) > 100 then --Updating load
		local h_load = globalPropertyfae("Strato/777/gear/brake_load", 2)
		set(h_load, load_total)
	elseif get(sys_R_press) < 100 and brakeSupply() > 100 then
		local h_load = globalPropertyfae("Strato/777/gear/brake_load", 1)
		set(h_load, load_total)
	else
		set(acc_load_current, load_total)
	end
end

function UpdateLdgTarget()
	if get(altn_gear) == 1 then
		--Unlock gear for alternate extension
		mlg_locked = 0 
		nose_gear_locked = 0
		mlg_target = 1
		nose_gear_target = 1
		altn_used = 1
	else
		if get(rmw_onground) == 0 and get(lmw_onground) == 0 and altn_used == 0 then
            if get(sys_C_press)>1000 then mlg_target=get(normal_gear)
            elseif mlg_locked==0 then mlg_target=1 end
            if noseSupply()>1000 then nose_gear_target=get(normal_gear)
            elseif nose_gear_locked==0 then nose_gear_target=1 end
		end
	end
	if get(altn_gear) == 0 and get(normal_gear) == 1 then
		altn_used = 0
	end
end

function UpdateBrakeTgt()
    L_brake_tgt,R_brake_tgt=0,0
	local man_tgt_l = get(man_brakes_L)
	local man_tgt_r = get(man_brakes_R)
	if get(rmw_onground) == 1 then
		R_brake_tgt = man_tgt_r
	elseif get(rmw_onground) == 0 and mlg_target == 0 then --Slowing the wheels down before landing gear is retracted
		if get(rmw_speed) / 6.28 > 0.5 then
			R_brake_tgt = 0.5
		else
			R_brake_tgt = 0
		end
	end
	if get(lmw_onground) == 1 then
		L_brake_tgt = man_tgt_l
	elseif get(lmw_onground) == 0 and mlg_target == 0 then
		if get(lmw_speed) / 6.28 > 0.5 then
			L_brake_tgt = 0.5
		else
			L_brake_tgt = 0
		end
	end
	
	if get(autobrk_apply) == 1 then
		L_brake_tgt = get(autobrk_act)
		R_brake_tgt = get(autobrk_act)
	end
end

local held={false,false}
local tillerInput=createGlobalPropertyf("Strato/777/gear/tiller_input",0)
for idx,side in ipairs({"left","right"}) do
    local key=idx
    local cmd=sasl.createCommand("Strato/777/commands/gear/tiller_"..side,"Hold tiller "..side)
    sasl.registerCommandHandler(cmd,1,function(phase) held[key]=phase~=SASL_COMMAND_END return 0 end)
end
local rolloutSteer=globalPropertyf("Strato/777/afds/land/steer")
local rolloutPhase=globalPropertyf("Strato/777/afds/land/phase")
local rolloutAP=globalPropertyi("Strato/777/afds/engaged")
function UpdateGearStrg(r_time)
    local input=lim(get(tillerInput)+(held[2] and 1 or 0)-(held[1] and 1 or 0),1,-1)
    local target,main=0,0
    local powered=noseSupply()>450
    if powered and get(nw_onground)==1 then
        if math.abs(input)>.01 then target=input*70
        elseif get(rolloutPhase)==4 and get(rolloutAP)==1 and math.abs(get(rudder_pedals))<.05 then
            target=lim(get(rolloutSteer),6,-6)
        else target=lim(get(rudder_pedals),1,-1)*7 end
    end
    local dt=math.max(0,get(f_time))
    local a=1-math.exp(-r_time*dt)
    local nose=get(nw_strg)+(target-get(nw_strg))*a
    set(nw_strg,nose)
    if powered and get(sys_C_press)>450 and math.abs(nose)>13 and get(throttle_pos)<.5 then
        main=(nose>0 and -1 or 1)*math.min(14,(math.abs(nose)-13)*14/57)
    end
    set(main_s_locked,math.abs(main)<.01 and math.abs(get(l_w_strg))<.1 and 1 or 0)
    for _,wheel in ipairs({r_w_strg,l_w_strg})do set(wheel,get(wheel)+(main-get(wheel))*a) end
    set(globalPropertyfae("Strato/777/hydraulics/load",8),.05*(math.abs(target)/70+math.abs(main)/14))
end

function IsNoseReady()
	local door = globalPropertyfae("Strato/777/gear/doors", 2)
	return get(door) == nose_door_tgt
end

function AreMlgReady()
	local n = 0
	for i=3,4 do
		local door = globalPropertyfae("Strato/777/gear/doors", i)
		if get(door) == mlg_door_tgt then
			n = n + 1
		end
	end
	return n == 2
end

function UpdateGearDoors()
	local door_step = 0
	--When there's enough air pressure, doors won't extend
	if get(tas) < 190 and get(tas) > 150 then
		door_step = 0.012 - 0.012 * (get(tas) - 150) / 40
	elseif get(tas) < 150 then
		door_step = 0.012
	end
	for i=1,4 do
		local door = globalPropertyfae("Strato/777/gear/doors", i)
		local c_door_tgt = nose_door_tgt
		if i > 2 then
			c_door_tgt = mlg_door_tgt
		end
		if c_door_tgt == 0 then
			if i == 1 then
				--Don't rise the small nose door if nose gear is deployed
				if get(nw_actual) ~= 0 then
					c_door_tgt = get(door) 
				end
			elseif i == 4 then
				--Rise right mlg door after left one 
				local door_L = globalPropertyfae("Strato/777/gear/doors", 3)
				if get(door_L) ~= 0 then
					c_door_tgt = get(door)
				end
			end
		end
		if (i>2 or get(valveClosed,4)==0 or get(altn_gear)==1) and get(door) ~= c_door_tgt then
			EvenAnim(door, c_door_tgt, door_step)
		end
	end
end

function UpdateActuatorPress()
	--Retracting gear only if wheels are stationary
	if get(valveClosed,4)==1 and get(altn_gear)==0 then
        nose_gear_locked=1
        actuator_press[1]=0
    elseif get(nw_actual) ~= nose_gear_target then
		if nose_gear_target == 0 and noseSupply() >= 700 then
			nose_door_tgt = 1
			if IsNoseReady() == true then
				nose_gear_locked = 0 --Unlocking gear to allow movement
				actuator_press[1] = 700 + (noseSupply() - 700) * 0.8
			end
		elseif nose_gear_target == 1 then
			nose_door_tgt = 1
			UpdateGearDoors()
			if IsNoseReady() == true then
				ldg_extend = 1
				nose_gear_locked = 0
				if noseSupply() >= 100 and get(altn_gear) == 0 then
					actuator_press[1] = 100
				else
					actuator_press[1] = 0
				end
			end
		end
	else
		if noseSupply() > 1000 and get(altn_gear) == 0 then --raise doors if pressure is normal and alternate extension is not used
			nose_door_tgt = 0
		end
		actuator_press[1] = 0
		nose_gear_locked = 1
	end
	
	if get(lmw_speed) / 6.28 < 0.5 and get(rmw_speed) / 6.28 < 0.5 and get(mlg_actual_R) ~= mlg_target then
		if mlg_target == 0 and get(sys_C_press) >= 1000 then
			--Gear retraction
			eag_claw_sync = 0
			eag_claw_adjust = false
			eag_claw_target[1] = 0
			eag_claw_target[2] = 0
			mlg_door_tgt = 1
			if AreMlgReady() then
				mlg_locked = 0 --Unlocking gear to allow movement
				eag_claw_sync = 0
				if get(mlg_actual_R) > 0.8 and get(custom_eag_L) == 0 and get(custom_eag_R) == 0 then
					actuator_press[2] = 1000 + (get(sys_C_press) - 1000) * 0.5
				else
					actuator_press[2] = get(sys_C_press)
				end
			end
		elseif mlg_target == 1 then
			set(kill_gear, 0)
			mlg_door_tgt = 1
			if AreMlgReady() then
				--Gear extension
				eag_claw_adjust = true
				ldg_extend = 1
				mlg_locked = 0
				if get(sys_C_press) >= 200 and get(altn_gear) == 0 then
					actuator_press[2] = 200
				else
					actuator_press[2] = 0
				end
			end
		end
	else
		if mlg_target == 0 then
			local avg_gear_pos = (get(nw_actual) + get(mlg_actual_L)) / 2
			if avg_gear_pos == 0 then
				set(kill_gear, 1)
			end
		end
		if get(sys_C_press) > 1000 and get(altn_gear) == 0 then --raise doors if pressure is normal and alternate extension is not used
			mlg_door_tgt = 0
		elseif get(altn_gear) == 1 then
			mlg_door_tgt = 1
		end
		eag_claw_target[1] = get(sim_eag_L) * mlg_target
		eag_claw_target[2] = get(sim_eag_R) * mlg_target
		if AreMlgReady() and eag_claw_adjust then 
			--setting up eagle claw for target
			if math.abs(get(custom_eag_L) - eag_claw_target[1]) < 0.08 and 
			   math.abs(get(custom_eag_R) - eag_claw_target[2]) < 0.08 then
				eag_claw_sync = mlg_target
			else
				eag_claw_sync = 0
			end
			eag_claw_adjust = false
		end
		if ldg_extend == 1 and get(custom_eag_L) == eag_claw_target[1] and get(custom_eag_R) == eag_claw_target[2] then
			ldg_extend = 0
		end
		--Locking gear
		actuator_press[2] = 0
		mlg_locked = 1
	end
	set(gear_load, 0.3 * (actuator_press[2] / 3000))
	set(act_press, actuator_press[2])
end

function MoveGear()
	local mlg_step = 0
	local nose_gear_step = 0
	-- Transit rates are per frame at 60 fps (see the f_time/0.0166 scaling below).
	-- They give a realistic full cycle of about 10 s instead of the ~19 s the old
	-- constants produced: main retraction 3000 psi -> 10.4 s, main extension
	-- 200 psi -> 9.9 s, nose retraction 2540 psi -> 9.5 s, nose extension
	-- 100 psi -> 8.8 s.
	--Updating main landing gear retraction speed
	if actuator_press[2] >= 1000 then
		mlg_step = 0.0016 * (actuator_press[2] - 1000) / 2000 * -1
	else
		mlg_step = 0.0021 * (1000 - actuator_press[2]) / 1000
	end
	--Updating nose landing gear retraction speed
	if actuator_press[1] >= 700 then
		nose_gear_step = 0.0020 * (actuator_press[1] - 700) / 2100 * -1
	else
		nose_gear_step = 0.0022 * (700 - actuator_press[1]) / 700
	end
	--Limiting nose landing gear deployment
	if get(nw_actual) + nose_gear_step >= 1 then
		set(nw_actual, 1)
	elseif get(nw_actual) + nose_gear_step <= 0 then
		set(nw_actual, 0)
	else
		set(nw_actual, get(nw_actual) + nose_gear_step * (1 - nose_gear_locked) * get(f_time) / 0.0166)
	end
	--Limiting main landing gear deployment
	if get(mlg_actual_R) + mlg_step >= 1 then
		set(mlg_actual_R, 1)
		set(mlg_actual_L, 1)
	elseif get(mlg_actual_R) + mlg_step <= 0 then
		set(mlg_actual_R, 0)
		set(mlg_actual_L, 0)
	else
		set(mlg_actual_R, get(mlg_actual_R) + mlg_step * (1 - mlg_locked) * get(f_time) / 0.0166)
		set(mlg_actual_L, get(mlg_actual_L) + mlg_step * (1 - mlg_locked) * get(f_time) / 0.0166)
	end
end

function UpdateDRefs()
	set(truck_L_max, math.max(unpack(truck_brake_temp_L)))
	set(truck_R_max, math.max(unpack(truck_brake_temp_R)))
	for i=1,3 do
		local truck_t_L = globalPropertyfae("Strato/777/gear/truck_L_temp", i)
		local truck_t_R = globalPropertyfae("Strato/777/gear/truck_R_temp", i)
		set(truck_t_L, truck_brake_temp_L[i])
		set(truck_t_R, truck_brake_temp_R[i])
	end
	set(custom_eag_L, eag_claw_target[1] * eag_claw_sync + (get(custom_eag_L) + (eag_claw_target[1] - get(custom_eag_L)) * get(f_time) * 0.9) * (1 - eag_claw_sync))
	set(custom_eag_R, eag_claw_target[2] * eag_claw_sync + (get(custom_eag_R) + (eag_claw_target[2] - get(custom_eag_R)) * get(f_time) * 0.9) * (1 - eag_claw_sync))
end

function onAirportLoaded()
	temp_v = get(c_time)
	brake_L_temp = get(oat)
	brake_R_temp = get(oat)
	for i=1,3 do
		truck_brake_temp_L[i] = get(oat)
		truck_brake_temp_R[i] = get(oat)
	end
	if get(on_ground) == 1 then
		set(park_brake_valve, 1)
		set(brake_press_L, 3100)
		set(brake_press_R, 3100)
		set(brake_qty_L, 0.02)
		set(brake_qty_R, 0.02)
		set(kill_gear, 0)
		set(gear_lever, 1)
	end
end

function update()
	set(gear_ovrd, 6)
	UpdateManualBraking()
	UpdateShuttleValve()
	UpdateGearDoors()
	set(handle_pos, get(handle_pos) + (get(gear_lever) - get(handle_pos)) * get(f_time) * 5)
	UpdateLdgTarget()
	UpdateBrakeTgt()
	UpdateActuatorPress()
	MoveGear()
	UpdateTruckBrakes()
	set(Xplane_park_brake, 0)
	ApplyBrakingWithAntiSkid(L_brake_tgt, R_brake_tgt)
	UpdateBrakeAcc()
	UpdateBrakeOnTime()
	UpdateBrakeTemperatures(0.5)
	UpdateTirePsi()
	UpdateDRefs()
	UpdateGearStrg(0.8)
end

function onModuleDone()
	set(gear_ovrd, 0)
end

onAirportLoaded() --This is to make sure that everything is set if sasl has been rebooted
