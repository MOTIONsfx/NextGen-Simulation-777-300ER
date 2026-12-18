--[[
*****************************************************************************************
* Script Name: fctl
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for flight controls.
*****************************************************************************************
--]]

addSearchPath(moduleDirectory .. "/Custom Module/")

include("misc_tools.lua")
include("constants.lua")
include("controls.lua")

--Finding sim datarefs

--Cockpit controls
yoke_roll_ratio = globalPropertyf("sim/cockpit2/controls/yoke_roll_ratio")
yoke_pitch_ratio = globalPropertyf("sim/cockpit2/controls/yoke_pitch_ratio")
yoke_heading_ratio = globalPropertyf("sim/cockpit2/controls/yoke_heading_ratio")
throttle_pos = globalPropertyf("sim/cockpit2/engine/actuators/throttle_jet_rev_ratio_all")
flap_handle = globalPropertyf("sim/cockpit2/controls/flap_ratio")
--Indicators
ra_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_pilot")
ra_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/radio_altimeter_height_ft_copilot")
altitude_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_pilot")
altitude_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_copilot")
altitude_stdby = globalPropertyf("sim/cockpit2/gauges/indicators/altitude_ft_stby")
tas_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/true_airspeed_kts_pilot")
cas_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
tas_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/true_airspeed_kts_copilot")
cas_copilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_copilot")
gs_kts = globalPropertyf("sim/cockpit2/gauges/indicators/ground_speed_kt")
--Engine indicators
engn_n2 = globalPropertyfa("sim/flightmodel/engine/ENGN_N2_")
--Weather and position
--Components of airspeed relative to l'avion.In SI units.
speed_x = globalPropertyf("sim/flightmodel/forces/vx_air_on_acf")
speed_y = globalPropertyf("sim/flightmodel/forces/vy_air_on_acf")
speed_z = globalPropertyf("sim/flightmodel/forces/vz_air_on_acf")
--Flight controls

--Ailerons, flaperons

outbd_ail_L = globalPropertyfae("sim/flightmodel2/wing/aileron2_deg", 5)
inbd_ail_L = globalPropertyfae("sim/flightmodel2/wing/aileron1_deg", 1)
outbd_ail_R = globalPropertyfae("sim/flightmodel2/wing/aileron2_deg", 6)
inbd_ail_R = globalPropertyfae("sim/flightmodel2/wing/aileron1_deg", 2)

--Spoilers

spoiler_L1 = globalPropertyfae("sim/flightmodel2/wing/spoiler2_deg", 3)
spoiler_L2 = globalPropertyfae("sim/flightmodel2/wing/spoiler1_deg", 3)
spoiler_6 = globalPropertyfae("sim/flightmodel2/wing/speedbrake1_deg", 1)
spoiler_7 = globalPropertyfae("sim/flightmodel2/wing/speedbrake2_deg", 1)
spoiler_R1 = globalPropertyfae("sim/flightmodel2/wing/spoiler2_deg", 4)
spoiler_R2 = globalPropertyfae("sim/flightmodel2/wing/spoiler1_deg", 4)
spoiler_8 = globalPropertyfae("sim/flightmodel2/wing/speedbrake2_deg", 2)
spoiler_9 = globalPropertyfae("sim/flightmodel2/wing/speedbrake1_deg", 2)

--Flaps, slats

flaps = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 2)
inbd_flap_L = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 1)
inbd_flap_R = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 2)
outbd_flap_L = globalPropertyfae("sim/flightmodel2/wing/flap2_deg", 3)
outbd_flap_R = globalPropertyfae("sim/flightmodel2/wing/flap2_deg", 4)
slat_1 = globalPropertyf("sim/flightmodel2/controls/slat1_deploy_ratio")
slat_2 = globalPropertyf("sim/flightmodel2/controls/slat2_deploy_ratio")

--Elevators

elevator_L = globalPropertyfae("sim/flightmodel2/wing/elevator1_deg",9)
elevator_R = globalPropertyfae("sim/flightmodel2/wing/elevator1_deg",10)

--Rudders

upper_rudder = globalPropertyfae("sim/flightmodel2/wing/rudder1_deg", 12)
bottom_rudder = globalPropertyfae("sim/flightmodel2/wing/rudder2_deg", 12)
--Reversers
L_reverser_deployed = globalPropertyiae("sim/cockpit2/annunciators/reverser_on", 1)
L_reverser_fail = globalPropertyi("sim/operation/failures/rel_revers0")
R_reverser_deployed = globalPropertyiae("sim/cockpit2/annunciators/reverser_on", 2)
R_reverser_fail = globalPropertyi("sim/operation/failures/rel_revers1")
--Operation
f_time = globalPropertyf("sim/operation/misc/frame_rate_period")

--Finding own datarefs
c_time = globalPropertyf("Strato/777/time/current")
on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")

pfc_roll_command = globalPropertyf("Strato/777/fctl/pfc/roll")
pfc_elevator_command = globalPropertyf("Strato/777/fctl/pfc/elevator")
pfc_rudder_command = globalPropertyf("Strato/777/fctl/pfc/rudder")
fbw_ail_ratio = globalPropertyf("Strato/777/fctl/ail_ratio")
fbw_flprn_ratio_l = globalPropertyf("Strato/777/fctl/flprn_ratio_l")
fbw_flprn_ratio_u = globalPropertyf("Strato/777/fctl/flprn_ratio_u")
--ACE command datarefs
ace_aileron = globalProperty("Strato/777/fctl/ace/ailrn_cmd")
ace_flaperon = globalProperty("Strato/777/fctl/ace/flprn_cmd")
ace_spoiler = globalProperty("Strato/777/fctl/ace/spoiler_cmd")
ace_elevator = globalProperty("Strato/777/fctl/ace/elevator_cmd")
ace_rudder = globalPropertyf("Strato/777/fctl/ace/rudder_cmd")
--PCU modes
pcu_aileron = globalProperty("Strato/777/fctl/pcu/ail")
pcu_flaperon = globalProperty("Strato/777/fctl/pcu/flprn")
pcu_elevator = globalProperty("Strato/777/fctl/pcu/elev")
pcu_rudder = globalProperty("Strato/777/fctl/pcu/rudder")
pcu_sp = globalProperty("Strato/777/fctl/pcu/sp")
--Flaps:
flap_mode = globalPropertyi("Strato/777/flaps/mode")
slat_mode = globalPropertyi("Strato/777/slats/mode")
flap_altn = globalPropertyi("Strato/777/pedestal/flap_altn")
flap_altn_re = globalPropertyi("Strato/777/pedestal/flap_altn_re")
slat_tgt = globalPropertyf("Strato/777/flaps/slat_tgt")
--Hydraulics:
sys_C_press = globalPropertyiae("Strato/777/hydraulics/press", 2)
--Indicators:
stall_speed = globalPropertyi("Strato/777/fctl/vstall") --For autoslats
--Failures:
flaps_jam_all_lt = globalPropertyi("Strato/777/failures/fctl/flap_jam_l")
flaps_jam_all_rt = globalPropertyi("Strato/777/failures/fctl/flap_jam_r")
slats_jam_all_inn = globalPropertyi("Strato/777/failures/fctl/slat_jam_inn")
slats_jam_all_out = globalPropertyi("Strato/777/failures/fctl/slat_jam_out")

--creating our own datarefs

--PCU modes: 
--0 - bypass
--1 - normal
--2 - blocking

--load indexation:
--1, 2 - spoilers
--3, 4 - ailerons
--5 - elevators
--6 - rudder
--7 - flaps
--8 - gear steering
--9 - gear deployment/retraction
--10, 11 - left and right reversers respectively

hyd_load = createGlobalPropertyfa("Strato/777/hydraulics/load", {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0})
flap_tgt = globalPropertyf("Strato/777/flaps/tgt")
flap_load_relief = createGlobalPropertyi("Strato/777/flaps/load_relief", 0) --set to 1 when load relief system is operating
flap_handle_used = createGlobalPropertyf("Strato/777/flaps/handle_used", 0)

flap_settings = {0, 1, 9, 15, 20, 25, 30}
flap_times = {0.4, 1.4, 8, 4.8, 1.9, 3.17}
flap_sys_md = FLAP_MD_PRI
local slatIsolated=globalPropertyi("Strato/777/hydraulics/slat_isolated")
slat_sys_md = FLAP_MD_PRI
autoslat_last_sec = -AUTOSLAT_HO_SEC

vec3d = {x = 0, y = 0, z = 0}

function vec3d:new(tmp)
    tmp = tmp or {}
    setmetatable(tmp, self)
    self.__index = self
    return tmp
end

--Control_sfc description:
--dref_ace - dataref for ACE command, NOT ACE status
--rt stands for response time
--vab, vad are velocity airborne begin and velocity airborne done respectively
--rt_coeff_damped - coefficient for calculation of response time as function of airspeed

Control_sfc = {full_up = 0, full_dn = 0, dref_pos = 0, dref_ace = 0, dref_pcu = 0, rt_nml = 0, rt_damped = 0, rt_coeff_damped = 0, vab = 0, vad = 0, load_idx = 1, load_max = 0.1} 

function ResetLoad()
	for i=1,6 do
		set(hyd_load, 0, i)
	end
end

function Control_sfc:new(tmp)
    tmp = tmp or {}
    setmetatable(tmp, self)
    self.__index = self
    return tmp
end

function Control_sfc:setPosForNegativeSpeed(cmpval, rt)
	if get(self.dref_pos) > cmpval then
		EvenAnim(self.dref_pos, self.full_dn, rt)
	elseif get(self.dref_pos) < -cmpval then
		EvenAnim(self.dref_pos, self.full_up, rt)
	else
		EvenAnim(self.dref_pos, 0, rt)
	end
end

function Control_sfc:updateLoad()
	if get(self.dref_pos) >= 0 then
		local tmp_pos = self.full_dn
		if self.full_dn == 0 then
			tmp_pos = self.full_up
		end
		set(hyd_load, get(hyd_load, self.load_idx) + self.load_max * get(self.dref_pos) / tmp_pos, self.load_idx)
	else
		set(hyd_load, get(hyd_load, self.load_idx) + self.load_max * get(self.dref_pos) / self.full_up, self.load_idx)
	end
end

function Control_sfc:updatePositionAil(airspeed, idx)
	if get(self.dref_pcu, idx) == 0 then
		if math.abs(airspeed.z) < self.vab then
			EvenAnim(self.dref_pos, self.full_dn, self.rt_damped)
		elseif math.abs(airspeed.z) >= self.vab and math.abs(airspeed.z) < self.vad then
			local rt = self.rt_damped + self.rt_coeff_damped * (math.abs(airspeed.z) - self.vab) ^ 2
			if airspeed.z >= 0 then
				local pos = self.full_dn - (airspeed.z - self.vab) * self.full_dn / (self.vad - self.vab)
				EvenAnim(self.dref_pos, pos, rt)
			else
				self:setPosForNegativeSpeed(1, rt)
			end
		else
			local rt = self.rt_damped + self.rt_coeff_damped * (self.vad - self.vab) ^ 2
			if airspeed.z >= 0 then
				EvenAnim(self.dref_pos, 0, rt)
			else
				self:setPosForNegativeSpeed(1, rt)
			end
		end
	elseif get(self.dref_pcu, idx) == 1 then
		EvenAnim(self.dref_pos, get(self.dref_ace, idx), self.rt_nml)
	elseif get(self.dref_pcu, idx) == 2 then
		EvenAnim(self.dref_pos, 0, self.rt_damped)
	end
	self:updateLoad()
end

function Control_sfc:updatePositionRud(airspeed)
	if get(self.dref_pcu) == 0 then
		local mov_x = 0
		local rt = self.rt_damped
		if math.abs(airspeed.x) >= self.vab then
			if airspeed.x < 0 then
				mov_x = self.full_up
			elseif airspeed.x > 0 then
				mov_x = self.full_dn
			end
		end
		if airspeed.z >= self.vab and airspeed.z < self.vad then
			local tmp = 1 - (airspeed.z - self.vab) / (self.vad - self.vab)
			mov_x = mov_x * tmp
		end
		local airspeed_sum = math.sqrt(airspeed.x^2 + airspeed.z^2)
		if airspeed_sum >= self.vab and airspeed_sum < self.vad then
			rt = self.rt_damped + self.rt_coeff_damped * (math.abs(airspeed_sum) - self.vab) ^ 2
		elseif airspeed_sum >= self.vad then
			rt = self.rt_damped + self.rt_coeff_damped * (self.vad - self.vab) ^ 2
		end
		EvenAnim(self.dref_pos, mov_x, rt)
	elseif get(self.dref_pcu) == 1 then
		EvenAnim(self.dref_pos, get(self.dref_ace), self.rt_nml)
	end
	self:updateLoad()
end

function UpdateReversers()
	local pressure_L = globalPropertyiae("Strato/777/hydraulics/press", 1)
	local h_load_L = globalPropertyfae("Strato/777/hydraulics/load", 10)
	local pressure_R = globalPropertyiae("Strato/777/hydraulics/press", 3)
	local h_load_R = globalPropertyfae("Strato/777/hydraulics/load", 11)
	set(L_reverser_fail, 6 * bool2num(get(pressure_L) < 300 or get(on_ground) == 0))
	set(h_load_L, 0.2 * bool2num(get(pressure_L) > 300) * get(L_reverser_deployed))
	set(R_reverser_fail, 6 * bool2num(get(pressure_R) < 300 or get(on_ground) == 0))
	set(h_load_R, 0.2 * bool2num(get(pressure_R) > 300) * get(R_reverser_deployed))
end

--Flaps

function GetClosestFlapSetting()
	local tmp = 1
	for i=1,7 do
		tmp = tmp + 1
		if FLAP_STGS[i] >= get(flaps) then
			return i
		end
	end
	return tmp
end

local extAvailable=globalPropertyfa("Strato/777/electrical/available")
local leftMain=globalPropertyf("Strato/777/cockpit/elec/left_main_bus_volts")
local rightMain=globalPropertyf("Strato/777/cockpit/elec/right_main_bus_volts")
local detent,secondaryMid=1,false
local limits={330,275,245,230,225,200,180}
local function liftValid(x,maxValue)
    return x==x and x>=-.02 and x<=maxValue+.02
end
local function inhibited()
    local votes=controlBit(get(engn_n2,1)<50)+controlBit(get(engn_n2,2)<50)+controlBit(get(extAvailable,2)==1)
    return get(on_ground)==1 and get(gs_kts)<40 and get(sys_C_press)<FLAP_MIN_SYS_C_PRESS_PSI and votes>=2
end
local function electric()
    return get(leftMain)>100 or get(rightMain)>100
end
function UpdateFlapMode()
    local l,r,lo,ro=get(inbd_flap_L),get(inbd_flap_R),get(outbd_flap_L),get(outbd_flap_R)
    if get(flap_altn)==1 then flap_sys_md=FLAP_MD_ALTN
    elseif not (liftValid(l,30) and liftValid(r,30) and liftValid(lo,30) and liftValid(ro,30))
        or math.max(math.abs(l-r),math.abs(lo-ro),math.abs(l-lo),math.abs(r-ro))>FLAP_MAX_LK_DEV then
        flap_sys_md=FLAP_MD_SEC_LOCK
    elseif get(sys_C_press)<FLAP_MIN_SYS_C_PRESS_PSI and not inhibited() and
        (math.abs(get(flap_tgt)-r)>.01 or flap_sys_md==FLAP_MD_SEC and r>.01) then flap_sys_md=FLAP_MD_SEC
    else flap_sys_md=FLAP_MD_PRI end
end
function UpdateSlatMode()
    local l,r=get(slat_1),get(slat_2)
    if get(flap_altn)==1 then slat_sys_md=FLAP_MD_ALTN
    elseif not liftValid(l,1) or not liftValid(r,1) or math.abs(l-r)>SLAT_MAX_LK_DEV then
        slat_sys_md=FLAP_MD_SEC_LOCK
    elseif (get(slatIsolated)==1 or get(sys_C_press)<FLAP_MIN_SYS_C_PRESS_PSI) and not inhibited()
        and (math.abs(get(slat_tgt)-l)>.001 or slat_sys_md==FLAP_MD_SEC and l>.001) then
        if slat_sys_md~=FLAP_MD_SEC then secondaryMid=math.abs(l-.5)<.01 end
        slat_sys_md=FLAP_MD_SEC
    else slat_sys_md=FLAP_MD_PRI end
end
local hydraulicLoad=globalPropertyfae("Strato/777/hydraulics/load",7)
function SetFlapTarget()
    local h=get(flap_handle)
    local requested=math.max(1,math.min(7,math.floor(h*6+.5)+1))
    local avg=(get(cas_pilot)+get(cas_copilot))*.5
    local permit=7
    while permit>3 and avg>limits[permit] do permit=permit-1 end
    local pri=flap_sys_md==FLAP_MD_PRI
    local blocked=pri and requested>1 and get(flaps)<.01 and get(slat_1)<.01
        and (avg>275 or math.max(get(altitude_pilot),get(altitude_copilot),get(altitude_stdby))>20000)
    local k=requested+8*permit+64*controlBit(blocked)+128*controlBit(pri)
    detent=controlResult(1,k,blocked and 1 or pri and math.min(requested,permit) or requested)
    local target=detent<=2 and 0 or FLAP_STGS[detent]
    if flap_sys_md==FLAP_MD_ALTN or flap_sys_md==FLAP_MD_SEC_LOCK then target=get(flaps)
    elseif target>get(flaps) then
        if math.min(get(slat_1),get(slat_2))<.499 then target=get(flaps)
        elseif target>20 and math.min(get(slat_1),get(slat_2))<.999 then target=math.max(20,get(flaps)) end
    end
    set(flap_tgt,target)
    set(flap_load_relief,controlBit(detent~=requested or slat_sys_md==FLAP_MD_SEC and avg>256 and detent>1))
    set(hydraulicLoad,pri and math.abs(target-get(flaps))>.01 and .2 or 0)
end

function GetFlapRate(actual, target)
	local pos = lim(actual, FLAP_STGS[#FLAP_STGS], FLAP_STGS[1])
	local segment = 1
	for i = 2, #FLAP_STGS - 1 do
		if pos >= FLAP_STGS[i] then
			segment = i
		end
	end
	--When retracting, use the segment below the current detent immediately.
	if target < actual and segment > 1 and pos == FLAP_STGS[segment] then
		segment = segment - 1
	end
	local travel = FLAP_STGS[segment + 1] - FLAP_STGS[segment]
	local duration = flap_times[segment]
	if duration <= 0 then
		return 0
	end
	return travel / duration
end

function GetFlapCurrent()
    if flap_sys_md==FLAP_MD_SEC_LOCK then return {get(inbd_flap_L),get(inbd_flap_R)} end
	local target_l = 0
	local target_r = 0
	local actual_l = get(inbd_flap_L)
	local actual_r = get(inbd_flap_R)
	local step = 0
	if flap_sys_md == FLAP_MD_PRI then
		target_l = get(flap_tgt)
		target_r = target_l
		step = GetFlapRate(actual_l, target_l) * get(f_time)
	elseif flap_sys_md == FLAP_MD_SEC then
		target_l = get(flap_tgt)
		target_r = target_l
		step = GetFlapRate(actual_l, target_l) * get(f_time) / 3
	elseif flap_sys_md == FLAP_MD_ALTN then
		if get(flap_altn_re) == FLAP_RE_SW_RETR then
			target_l = 0
			target_r = 0
		elseif get(flap_altn_re) == FLAP_RE_SW_OFF then
			target_l = actual_l
			target_r = actual_r
		else
			target_l = math.max(FLAP_ALTN_EXT_MAX, actual_l)
			target_r = math.max(FLAP_ALTN_EXT_MAX, actual_r)
		end
		step = GetFlapRate(actual_l, target_l) * get(f_time) / 3
	end
	local gtp_l = target_l
	local gtp_r = target_r
	if math.abs(target_l - actual_l) > 2*step then
		gtp_l = actual_l + step * (-bool2num(target_l < actual_l) + bool2num(target_l > actual_l))
	end
	if math.abs(target_r - actual_r) > 2*step then
		gtp_r = actual_r + step * (-bool2num(target_r < actual_r) + bool2num(target_r > actual_r))
	end
	return {gtp_l, gtp_r}
end

--these functions set a bunch of datarefs for flight controls to the same value. I guess this is needed because of something in plane maker
function UpdateRudder(value)
	set(upper_rudder, value)
	set(bottom_rudder, value)
end

function DoLiftDevHavePower(mode)
    if mode==FLAP_MD_PRI then return controlBit(get(sys_C_press)>=FLAP_MIN_SYS_C_PRESS_PSI) end
    if mode==FLAP_MD_SEC_LOCK then return 0 end
    return controlBit(electric() and (mode==FLAP_MD_ALTN or not inhibited()))
end

function SetSlatPos(tgt, resp)
	local have_power = DoLiftDevHavePower(slat_sys_md)
    if slat_sys_md==FLAP_MD_PRI and get(slatIsolated)==1 then have_power=0 end
	if get(slats_jam_all_out) == 0 and have_power == 1 then
		set(slat_2, EvenChange(get(slat_2), tgt, resp))
	else
		set(slat_2, get(slat_2))
	end
	if get(slats_jam_all_inn) == 0 and have_power == 1 then
		set(slat_1, EvenChange(get(slat_1), tgt, resp))
	else
		set(slat_1, get(slat_1))
	end
end

function UpdateSlats()
    if slat_sys_md==FLAP_MD_SEC_LOCK then return end
    local tgt=get(slat_1)
    local actual=math.max(get(inbd_flap_R),get(inbd_flap_L))
    local cas=(get(cas_pilot)+get(cas_copilot))*.5
    local resp=SLAT_ALTN_RT
    if slat_sys_md==FLAP_MD_ALTN then
        if get(flap_altn_re)==FLAP_RE_SW_EXT then tgt=math.max(.5,tgt)
        elseif get(flap_altn_re)==FLAP_RE_SW_RETR and actual<=.01 then tgt=0 end
    elseif slat_sys_md==FLAP_MD_SEC then
        if detent==1 and actual<=.01 then tgt=0; secondaryMid=false
        else
            if detent>5 then secondaryMid=false end
            tgt=(secondaryMid or cas>256) and .5 or 1
        end
    else
        resp=SLAT_NML_RT
        if detent>=2 and detent<=5 and get(on_ground)==0 and cas>=40 and cas<=get(stall_speed) then
            autoslat_last_sec=get(c_time)
        end
        local auto=detent>=2 and detent<=5 and get(on_ground)==0 and get(c_time)<autoslat_last_sec+AUTOSLAT_HO_SEC
        if detent>5 or actual>20.01 or auto then tgt=1
        elseif detent>1 or actual>.01 then tgt=.5
        else tgt=0 end
    end
    set(slat_tgt,tgt)
    SetSlatPos(tgt,resp)
end

function UpdateFlaps(values)
	local have_power = DoLiftDevHavePower(flap_sys_md)
	if get(flaps_jam_all_lt) == 0 and have_power == 1 then
		set(inbd_flap_L, values[1])
		set(outbd_flap_L, values[1])
	else
		set(inbd_flap_L, get(inbd_flap_L))
		set(outbd_flap_L, get(outbd_flap_L))
	end
	if get(flaps_jam_all_rt) == 0 and have_power == 1 then
		set(inbd_flap_R, values[2])
		set(outbd_flap_R, values[2])
	else
		set(inbd_flap_R, get(inbd_flap_R))
		set(outbd_flap_R, get(outbd_flap_R))
	end
end

airspeed_vec = vec3d:new{x = 0, y = 0, z = 0}
sp_L1 = Control_sfc:new{full_up = 60, full_dn = 0, dref_pos = spoiler_L1, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 1.4, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 1, load_max = 0.025}
sp_L2 = Control_sfc:new{full_up = 45, full_dn = 0, dref_pos = spoiler_L2, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 0.47, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 1, load_max = 0.025}
sp_6 = Control_sfc:new{full_up = 60, full_dn = 0, dref_pos = spoiler_6, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 1.4, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 1, load_max = 0.025}
sp_7 = Control_sfc:new{full_up = 60, full_dn = 0, dref_pos = spoiler_7, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 1.4, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 1, load_max = 0.025}
sp_R1 = Control_sfc:new{full_up = 60, full_dn = 0, dref_pos = spoiler_R1, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 1.4, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 2, load_max = 0.025}
sp_R2 = Control_sfc:new{full_up = 45, full_dn = 0, dref_pos = spoiler_R2, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 0.47, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 2, load_max = 0.025}
sp_8 = Control_sfc:new{full_up = 60, full_dn = 0, dref_pos = spoiler_8, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 1.4, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 1, load_max = 0.025}
sp_9 = Control_sfc:new{full_up = 60, full_dn = 0, dref_pos = spoiler_9, dref_ace = ace_spoiler, dref_pcu = pcu_sp, rt_nml = 1.4, rt_damped = 0.01, rt_coeff_damped = 0.001, vab = 0, vad = 0, load_idx = 1, load_max = 0.025}
ail_L = Control_sfc:new{full_up = -33, full_dn = 19, dref_pos = outbd_ail_L, dref_ace = ace_aileron, dref_pcu = pcu_aileron, rt_nml = 0.55, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 30, vad = 50, load_idx = 3, load_max = 0.08}
ail_R = Control_sfc:new{full_up = -33, full_dn = 19, dref_pos = outbd_ail_R, dref_ace = ace_aileron, dref_pcu = pcu_aileron, rt_nml = 0.55, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 10, vad = 20, load_idx = 3, load_max = 0.08}
flprn_L = Control_sfc:new{full_up = -11, full_dn = 37, dref_pos = inbd_ail_L, dref_ace = ace_flaperon, dref_pcu = pcu_flaperon, rt_nml = 0.55, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 20, vad = 41, load_idx = 4, load_max = 0.07}
flprn_R = Control_sfc:new{full_up = -11, full_dn = 37, dref_pos = inbd_ail_R, dref_ace = ace_flaperon, dref_pcu = pcu_flaperon, rt_nml = 0.55, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 20, vad = 41, load_idx = 4, load_max = 0.07}
elev_L = Control_sfc:new{full_up = -33, full_dn = 27, dref_pos = elevator_L, dref_ace = ace_elevator, dref_pcu = pcu_elevator, rt_nml = 0.6, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 15, vad = 34, load_idx = 5, load_max = 0.1}
elev_R = Control_sfc:new{full_up = -33, full_dn = 27, dref_pos = elevator_R, dref_ace = ace_elevator, dref_pcu = pcu_elevator, rt_nml = 0.6, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 15, vad = 34, load_idx = 5, load_max = 0.1}
rudder_top = Control_sfc:new{full_up = -27, full_dn = 27, dref_pos = upper_rudder, dref_ace = ace_rudder, dref_pcu = pcu_rudder, rt_nml = 0.5, rt_damped = 0.008, rt_coeff_damped = 0.001, vab = 1, vad = 4, load_idx = 6, load_max = 0.1}

function update()
	airspeed_vec.x = get(speed_x)
	airspeed_vec.z = get(speed_z)
	ResetLoad()
	--Move flight controls in sim
	sp_L1:updatePositionAil(airspeed_vec, SPOILER_1_5)
	sp_L2:updatePositionAil(airspeed_vec, SPOILER_4)
	sp_6:updatePositionAil(airspeed_vec, SPOILER_6)
	sp_7:updatePositionAil(airspeed_vec, SPOILER_7)
	sp_R1:updatePositionAil(airspeed_vec, SPOILER_10_14)
	sp_R2:updatePositionAil(airspeed_vec, SPOILER_11)
	sp_8:updatePositionAil(airspeed_vec, SPOILER_8)
	sp_9:updatePositionAil(airspeed_vec, SPOILER_9)
	ail_L:updatePositionAil(airspeed_vec, 1)
	ail_R:updatePositionAil(airspeed_vec, 2)
	flprn_L:updatePositionAil(airspeed_vec, 1)
	flprn_R:updatePositionAil(airspeed_vec, 2)
	elev_L:updatePositionAil(airspeed_vec, 1)
	elev_R:updatePositionAil(airspeed_vec, 2)
	rudder_top:updatePositionRud(airspeed_vec)
	UpdateFlapMode()
	UpdateSlatMode()
	UpdateReversers()
	SetFlapTarget()
	UpdateFlaps(GetFlapCurrent())
	UpdateSlats()
	set(bottom_rudder, get(upper_rudder))
	set(slat_mode, slat_sys_md)
	set(flap_mode, flap_sys_md)
end

function onAirportLoaded()
	if get(flap_handle)>.1 and get(ra_pilot)>100 and get(cas_pilot)<200 then
		SetFlapTarget()
		UpdateSlats()
	end
	set(slat_mode, slat_sys_md)
	set(flap_mode, flap_sys_md)
end

onAirportLoaded()
