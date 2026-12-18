--[[
*****************************************************************************************
* Script Name: speed_calc
* Author Name: discord/bruh4096#4512(Tim G.)
* Script Description: Code for calculation of critical flight speeds
*****************************************************************************************
--]]

include("misc_tools.lua")

--Getting handles to sim datarefs

--Controls
tas = globalPropertyf("sim/flightmodel/position/true_airspeed")
cas_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/airspeed_kts_pilot")
flaps = globalPropertyfae("sim/flightmodel2/wing/flap1_deg", 1)
--Indicators
vspeed = globalPropertyf("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
gs_dref = globalPropertyf("sim/cockpit2/gauges/indicators/ground_speed_kt")

track_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/ground_track_mag_copilot")
mag_heading_pilot = globalPropertyf("sim/cockpit2/gauges/indicators/heading_AHARS_deg_mag_copilot")
--Physics
curr_pressure = globalPropertyf("sim/physics/earth_pressure_p")
--Weights
total_weight = globalPropertyf("sim/flightmodel/weight/m_total")
total_fuel = globalPropertyf("sim/flightmodel/weight/m_fuel_total")
--Weather
air_density = globalPropertyf("sim/weather/rho")
sound_speed = globalPropertyf("sim/weather/speed_sound_ms")
--Operation
on_ground = globalPropertyi("sim/flightmodel/failures/onground_any")

--Finding own datarefs

max_allowable = globalPropertyi("Strato/777/fctl/vmax")
stall_speed = globalPropertyi("Strato/777/fctl/vstall")
manuever_speed = globalPropertyi("Strato/777/fctl/vmanuever")

fpv_pitch = globalPropertyf("Strato/777/autopilot/fpv_pitch")
fpv_roll = globalPropertyf("Strato/777/autopilot/fpv_roll")

--Creating own datarefs

vs_indicated = createGlobalPropertyi("Strato/777/displays/pfd/vspeed", 0)

flap_settings = {0, 0, 9, 15, 20, 25, 30}
cas_limits = {330, 275, 245, 230, 225, 200, 180}
flap_drag_coeff = {1.18, 1.75, 2, 2.1, 2.23, 2.44, 2.56}


FPV_PITCH_ABS_LIM_DEG = 20
FPV_ROLL_ABS_LIM_DEG = 30


function updateFPV()
    local fpv_pitch_deg = 0
    if get(on_ground) == 0 then
        fpv_pitch_deg = getFPA(get(gs_dref), get(vspeed))
    end
    local fpv_roll_deg = get(track_pilot) - get(mag_heading_pilot)
    set(fpv_pitch, lim(fpv_pitch_deg, FPV_PITCH_ABS_LIM_DEG, -FPV_PITCH_ABS_LIM_DEG))
    set(fpv_roll, lim(fpv_roll_deg, FPV_ROLL_ABS_LIM_DEG, -FPV_ROLL_ABS_LIM_DEG))
end

local rightFlap=globalPropertyfae("sim/flightmodel2/wing/flap1_deg",2)
local outer=globalPropertyfa("sim/flightmodel2/wing/flap2_deg")
local gear=globalPropertyfa("sim/flightmodel2/gear/deploy_ratio")
local slat=globalPropertyf("sim/flightmodel2/controls/slat1_deploy_ratio")
local staticPressure=globalPropertyf("sim/weather/aircraft/barometer_current_pas")
local function valid(x) return x==x and x>=0 and x<=30.1 end
function update()
    updateFPV()
    local tmp=get(vspeed)%50
    set(vs_indicated,get(vspeed)-tmp+50*round(tmp/50))
    local low,high=31,0
    for _,f in ipairs{get(flaps),get(rightFlap),get(outer,3),get(outer,4)} do
        if valid(f) then low=math.min(low,f); high=math.max(high,f) end
    end
    if low==31 then low=0 end
    local minStage=get(slat)>=.49 and 2 or 1
    local maxStage=get(slat)>.001 and 2 or 1
    for i=3,7 do
        if low>=flap_settings[i]-.02 then minStage=i end
        if high>flap_settings[i-1]+.02 then maxStage=i end
    end
    local vmax=cas_limits[maxStage]
    if math.max(get(gear,1),get(gear,2),get(gear,3))>.01 then vmax=math.min(270,vmax) end
    -- Convert the aircraft's Mach .89 limit to calibrated airspeed.
    local p=get(staticPressure)
    if p>1000 and p<120000 then
        local qc=p*((1+.2*.89^2)^3.5-1)
        vmax=math.min(vmax,661.48*math.sqrt(5*((1+qc/101325)^(2/7)-1)))
    end
    set(max_allowable,math.floor(vmax+.5))
    local mass=get(total_weight)
    if mass>0 and mass<500000 then
        -- Model lift coefficients and equivalent airspeed, including fuel.
        local vs=math.sqrt(2*mass*9.80665/(1.225*flap_drag_coeff[minStage]*428.8))*1.943844
        local red=vs*1.05
        set(stall_speed,math.floor(red+.5))
        set(manuever_speed,math.floor(math.max(red+1,vs*1.3-10)+.5))
    end
end
