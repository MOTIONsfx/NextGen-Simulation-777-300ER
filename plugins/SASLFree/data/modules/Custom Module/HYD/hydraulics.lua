--[[
*****************************************************************************************
* Script Name: Hydraulic
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for Hydraulic systems.
*****************************************************************************************
--]]

addSearchPath(moduleDirectory .. "/Custom Module/HYD/graphics")
addSearchPath(moduleDirectory .. "/Custom Module/")

include("misc_tools.lua")
include("constants.lua")

--Finding sim datarefs

--Cockpit controls
battery = globalPropertyiae("sim/cockpit2/electrical/battery_on", 1)
speedbrake_handle = globalPropertyf("sim/cockpit2/controls/speedbrake_ratio")
--Speeds
ias = globalPropertyf("sim/flightmodel/position/indicated_airspeed2")
tas = globalPropertyf("sim/flightmodel/position/true_airspeed") --true airspeed in meters per second. Needed for accurate drooping
--Indicators
ra_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
ra_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_copilot")
--Weather and position
oat = globalPropertyf("sim/cockpit2/temperature/outside_air_temp_degc")
t_phi = globalPropertyf("sim/flightmodel/position/true_phi") --bank angle
--Flight controls
flaps = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 1)
f_time = globalPropertyf("sim/operation/misc/frame_rate_period")
--Engines
engine_1_n2 = globalPropertyfae("sim/flightmodel/engine/ENGN_N2_", 1)
engine_2_n2 = globalPropertyfae("sim/flightmodel/engine/ENGN_N2_", 2)
--Ground collision
on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")

--Finding own datarefs

c_time = globalPropertyf("Strato/777/time/current")
act_press = globalPropertyi("Strato/777/gear/actuator_press")
brake_sys = globalPropertyi("Strato/777/gear/shuttle_valve") --position of the brake shuttle valve
brake_qty_L = globalPropertyf("Strato/777/gear/qty_brake_L") --overall fluid quantity in left brakes
brake_qty_R = globalPropertyf("Strato/777/gear/qty_brake_R") --overall fluid quantity in left brakes

--Creating datarefs

hyd_qty = createGlobalPropertyfa("Strato/777/hydraulics/qty", {0.98, 0.95, 0.97})
system_load = createGlobalPropertyfa("Strato/777/hydraulics/sys_load", {0, 0, 0}) --hydraulic load per every system
hyd_pressure = createGlobalPropertyia("Strato/777/hydraulics/press", {50, 50, 50}) --this dataref is shared bc we need it to be readable from xtlua smh
demand_pumps_state = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/state", {0, 0, 0, 0})
demand_pumps_actual = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/actual", {0, 0, 0, 0})
demand_pumps_past = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/past", {0, 0, 0, 0})
hyd_ovht_demand = createGlobalPropertyfa("Strato/777/hydraulics/pump/demand/ovht", {0, 0, 0, 0})
hyd_fail_demand = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/fail", {0, 0, 0, 0})
demand_fault = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/fault", {0, 0, 0, 0}) --status of the light itself
demand_fault_physical = createGlobalPropertyfa("Strato/777/hydraulics/pump/demand/fault_physical", {0, 0, 0, 0})
demand_fault_tgt = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/fault_tgt", {0, 0, 0, 0})
primary_pumps_state = createGlobalPropertyia("Strato/777/hydraulics/pump/primary/state", {1, 0, 0, 1})
primary_pumps_actual = createGlobalPropertyia("Strato/777/hydraulics/pump/primary/actual", {0, 0, 0, 0})
primary_pumps_past = createGlobalPropertyia("Strato/777/hydraulics/pump/primary/past", {0, 0, 0, 0})
hyd_ovht_primary = createGlobalPropertyfa("Strato/777/hydraulics/pump/primary/ovht", {0, 0, 0, 0})
hyd_fail_primary = createGlobalPropertyia("Strato/777/hydraulics/pump/primary/fail", {0, 0, 0, 0})
primary_fault = createGlobalPropertyia("Strato/777/hydraulics/pump/primary/fault", {0, 0, 0, 0})

local t1 = 0 --For updating temperatures

hyd_temp = {0, 0, 0}

brake_qty_past = {0, 0}

-- Quantity status is shared by STAT, HYD and the upper EICAS.
-- 0 normal, 1 low, 2 refill, 3 overfill. Pump indications are -1 failed, 0 off, 1 pressurized, 2 invalid.
local quantityStatus = createGlobalPropertyia("Strato/777/hydraulics/qty_status", {0, 0, 0})
local primaryInd = createGlobalPropertyia("Strato/777/hydraulics/pump/primary/indication", {0, 0, 0, 0})
local demandInd = createGlobalPropertyia("Strato/777/hydraulics/pump/demand/indication", {0, 0, 0, 0})

include("HYD/hydraulic_network.lua")
HydNetwork.bind(primaryInd, demandInd)

hyd_qty_initial = {0.98, 0.95, 0.97}

function GetMaxHydPress() --since some things are driven by all 3 hydraulic systems, we need to know the maximum pressure
	local pressure_L = globalPropertyiae("Strato/777/hydraulics/press", 1)
	local pressure_C = globalPropertyiae("Strato/777/hydraulics/press", 2)
	local pressure_R = globalPropertyiae("Strato/777/hydraulics/press", 3)
	return math.max(get(pressure_L), get(pressure_C), get(pressure_R))
end

local sourceCount=globalPropertyf("Strato/777/electrical/online_sources")
local shedC2=globalPropertyf("Strato/777/electrical/c2_shed")
local duct=globalPropertyfa("Strato/777/air/duct_press")
local electricalReady=globalPropertyf("Strato/777/electrical/ready")
local mainAC={globalPropertyf("Strato/777/cockpit/elec/left_main_bus_volts"),
              globalPropertyf("Strato/777/cockpit/elec/right_main_bus_volts")}
function HydraulicAC(side)
    if get(electricalReady)~=1 then return IsAcConnected()==1 end
    return get(mainAC[side])>30
end
function GetPrimaryPumpState(idx)
	local pump_state = globalPropertyiae("Strato/777/hydraulics/pump/primary/state", idx)
	local fault = globalPropertyiae("Strato/777/hydraulics/pump/primary/fail", idx) 
	if get(fault) == 1 then
		return -1
	end
	if idx == 1 then
		if get(pump_state) == 1 and get(engine_1_n2) >= HYD_EDP_MIN_N2 then
			return 1
		end
	elseif idx == 2 then
		if HydraulicAC(1) and get(pump_state) == 1 then
			return 1
		end
	elseif idx == 3 then
        -- FCOM 13.20.2. One source feeding two buses is still one source.
        if get(pump_state)==1 and HydraulicAC(2) and get(sourceCount)>0 then
            local c1=globalPropertyiae("Strato/777/hydraulics/pump/primary/state",2)
            if get(c1)==0 or get(shedC2)==0 then return 1 end
        end
    else
        if get(pump_state) == 1 and get(engine_2_n2) >= HYD_EDP_MIN_N2 then
			return 1
		end
	end
	return 0
end

function GetDemandPumpState(idx)
    return get(demand_pumps_actual,idx)
end

function UpdateHydIndications()
    local ground = get(on_ground) == 1
    for i = 1, 3 do
        -- AMM 29-30-00-006. Remove float32 representation noise without
        -- rounding to the two display digits before comparing thresholds.
        local q = Round(get(hyd_qty, i), 6)
        local status = 0
        if q <= 0.40 or (get(quantityStatus, i) == 1 and q <= 0.42) then
            status = 1
        elseif ground and q <= 0.75 then
            status = 2
        elseif ground and q >= 1.20 then
            status = 3
        end
        set(quantityStatus, status, i)
    end
end

function GetNWorkingHydPumps(sys)
    local count=0
    for i=1,4 do
        if GetSysIdx(i)==sys then
            if HydNetwork.feedsMain(i) then count=count+1 end
            if get(demand_pumps_actual,i)==1 then count=count+1 end
        end
    end
    return count
end

function UpdateSysLoad()
	for i=1,3 do set(system_load,0,i) end
	local sys_operative = {} --All indexes of systems that have at least 1 pump working go here
	local n_sys_operative = 0
	--Counting operative hydraulic systems
	for i=1,3 do
		if GetNWorkingHydPumps(i) >= 1 then
			table.insert(sys_operative, n_sys_operative + 1, i)
			n_sys_operative = n_sys_operative + 1
		end
	end
	if n_sys_operative > 0 then
		local load_all = 0
		--Summing load on all systems
		for i=1,6 do
			local h_load = globalPropertyfae("Strato/777/hydraulics/load", i)
			load_all = load_all + get(h_load)
		end
		for i=1,n_sys_operative do
			local load_c = 0
			local load_l = 0
			local load_r = 0
			local h_load = globalPropertyfae("Strato/777/hydraulics/sys_load", sys_operative[i])
			if sys_operative[i] == 1 then
				local h_load_l = globalPropertyfae("Strato/777/hydraulics/load", 10)
				load_l = get(h_load_l)
			elseif sys_operative[i] == 2 then
				for i=7,9 do
					local h_load_c = globalPropertyfae("Strato/777/hydraulics/load", i)
					load_c = load_c + get(h_load_c)
				end
				local brake_load = globalPropertyfae("Strato/777/gear/brake_load", sys_operative[i] - 1)
				load_c = load_c + get(brake_load) * 0.1
			elseif sys_operative[i] == 3 then
				local brake_load = globalPropertyfae("Strato/777/gear/brake_load", sys_operative[i] - 1)
				local h_load_r = globalPropertyfae("Strato/777/hydraulics/load", 11)
				load_r = get(h_load_r) + get(brake_load) * 0.3
			end
			set(h_load, Round(load_all, 2) + load_c + load_r + load_l)
		end
	end
end

local coolingTanks = {1, 3, 3}
local coolingFuel = {2268, 3311, 2268}
local tankFuel = globalPropertyfa("sim/flightmodel/weight/m_fuel")
function UpdateTemperatures(delay)
    local now = get(c_time)
    if now < t1 then t1 = now end
    if now - t1 >= delay then
        -- Integrate once per circuit, including center. Avoid division by
        -- ambient temperature when crossing zero degrees.
        local ambient = get(oat)
        for sys = 1, 3 do
            local fuel = get(tankFuel, coolingTanks[sys])
            local required = coolingFuel[sys] * math.max(0, ambient) / 15
            local excess = hyd_temp[sys] - ambient
            if fuel < required and fuel < coolingFuel[sys] then
                local heat = GetNWorkingHydPumps(sys) * 0.01
                local cooling = excess * 0.00002 * get(tas)
                hyd_temp[sys] = hyd_temp[sys] + (coolingFuel[sys] - fuel) * (heat - cooling) / 2267
            else
                hyd_temp[sys] = hyd_temp[sys] - excess * 0.01
            end
        end
        t1 = now
    end
end

local fluidTime=0
function UpdateQuantity()
    local now=get(c_time)
    local dt=math.max(0,now-fluidTime)
    fluidTime=now
	press_max = {3050, 3290, 3050}
	for i=1,3 do
		local h_temp = hyd_temp[i]
		local qty = globalPropertyfae("Strato/777/hydraulics/qty", i)
		local press = globalPropertyiae("Strato/777/hydraulics/press", i)
		local lost = HydNetwork.leak(i,dt)
        hyd_qty_initial[i] = math.max(0,hyd_qty_initial[i]-lost)
        if lost>0 then set(qty,math.max(0,get(qty)-lost)) end
        local qty_initial = hyd_qty_initial[i]
		local increase = 0
		if i == get(brake_sys) then
			local brake_load = globalPropertyfae("Strato/777/gear/brake_load", get(brake_sys) - 1)
			increase = brake_qty_past[1] - get(brake_qty_L) + brake_qty_past[2] - get(brake_qty_R)
			brake_qty_past[1] = get(brake_qty_L)
			brake_qty_past[2] = get(brake_qty_R)
			hyd_qty_initial[i] = hyd_qty_initial[i] + increase
			increase = increase - 0.03 * (math.max(0,get(press) - 50) / press_max[i] + 3 * (get(system_load, i) - get(brake_load) * 0.3))
		else
			--increase = - 0.03 * (math.max(0,get(press) - 50) / press_max[i] + 4 * get(system_load, i))
		end
		if math.abs(h_temp - get(oat)) >= 20 then --the higher the temperature, the higher the oil density => qty will increase with temperature
			increase = increase + math.floor((h_temp - get(oat)) / 20) * 0.03
		end
		if get(qty) ~= qty_initial + increase then
			set(qty, get(qty) + (qty_initial + increase - get(qty)) * (1-math.exp(-0.6*dt)))
		end
		if get(qty) < 0 then
			set(qty, 0)
		end
	end
end

local initialized=false
function update()
    if not initialized then
        onAirportLoaded()
        if not initialized then return end
    end
	UpdateSysLoad()
	UpdateQuantity()
    UpdateTemperatures(0.5)
    HydNetwork.update(duct,false)
	UpdateHydIndications()
end

function onAirportLoaded() --set all the pressures and pumps to normal if engines are running
	local mixture = globalPropertyf("sim/cockpit2/engine/actuators/mixture_ratio_all")
    -- XTLua publishes duct pressure after SASL constructs the components.
    -- Defer the initial solve until both inputs exist, including on reload.
    initialized=type(get(duct,1))=="number" and type(get(duct,2))=="number"
    if not initialized then return end
    fluidTime,t1=get(c_time),get(c_time)
    HydNetwork.reset(fluidTime)
    for i = 1, 3 do set(quantityStatus, 0, i) end
    if get(mixture) == 1 then
		for i=1,4 do
			local demand = globalPropertyiae("Strato/777/hydraulics/pump/demand/state", i)
			local primary = globalPropertyiae("Strato/777/hydraulics/pump/primary/state", i)
			local sys_idx = GetSysIdx(i)
			local pressure = globalPropertyiae("Strato/777/hydraulics/press", sys_idx)
			set(pressure, 3000)
			set(demand, 1)
			set(primary, 1)
		end
	end
    HydNetwork.update(duct,true)
    UpdateHydIndications()
end
